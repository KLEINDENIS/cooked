#!/usr/bin/env bash
# =====================================================================
# QUESTION 1 - ANSIBLE PLAYBOOK  (run each STEP one at a time, in order)
# Copy and paste one step, press Enter, then move to the next.
# =====================================================================

# ---------- STEP 1: Install Ansible ----------
sudo apt update && sudo apt install -y ansible

# ---------- STEP 2: Create a working folder ----------
mkdir -p ~/ansible-task && cd ~/ansible-task

# ---------- STEP 3: Create the inventory file (target = localhost) ----------
cat > inventory.ini <<'EOF'
[webservers]
localhost ansible_connection=local
EOF

# ---------- STEP 4: Create the custom HTML file ----------
cat > index.html <<'EOF'
<!DOCTYPE html>
<html>
<head><title>Deployed by Ansible</title></head>
<body>
  <h1>Hello from Ansible!</h1>
  <p>Apache and MariaDB were installed automatically.</p>
</body>
</html>
EOF

# ---------- STEP 5: Create the playbook ----------
# Covers: (i) install Apache+MariaDB  (ii) start+enable services
#         (iii) copy index.html       (iv) variables for package names
cat > site.yml <<'EOF'
---
- name: Install and configure Apache and MariaDB
  hosts: webservers
  become: true

  vars:                                   # (iv) variables for package names
    apache_pkg: "{{ 'apache2' if ansible_os_family == 'Debian' else 'httpd' }}"
    mariadb_pkg: mariadb-server
    mariadb_svc: mariadb
    web_root: /var/www/html

  tasks:
    - name: Update apt cache (Debian/Ubuntu)
      ansible.builtin.apt:
        update_cache: true
      when: ansible_os_family == "Debian"

    - name: Install Apache and MariaDB                      # (i)
      ansible.builtin.package:
        name:
          - "{{ apache_pkg }}"
          - "{{ mariadb_pkg }}"
        state: present

    - name: Start and enable Apache and MariaDB             # (ii)
      ansible.builtin.service:
        name: "{{ item }}"
        state: started
        enabled: true
      loop:
        - "{{ apache_pkg }}"
        - "{{ mariadb_svc }}"
      ignore_errors: "{{ ansible_check_mode }}"   # lets dry-run pass on a fresh machine

    - name: Copy custom index.html                          # (iii)
      ansible.builtin.copy:
        src: index.html
        dest: "{{ web_root }}/index.html"
        mode: "0644"
EOF

# ---------- STEP 6: Check the syntax ----------
ansible-playbook -i inventory.ini site.yml --syntax-check

# ---------- STEP 7: Dry run (no changes made) - take a screenshot of this ----------
ansible-playbook -i inventory.ini site.yml --check -K

# ---------- STEP 8: Real run - take a screenshot of this ----------
ansible-playbook -i inventory.ini site.yml -K

# ---------- STEP 9: Verify the result ----------
curl http://localhost
systemctl status apache2 --no-pager | head -5
systemctl status mariadb --no-pager | head -5

# ---------- STEP 10 (BONUS): Organise with roles ----------
ansible-galaxy init roles/webstack
cp index.html roles/webstack/files/

cat > roles/webstack/defaults/main.yml <<'EOF'
---
apache_pkg: "{{ 'apache2' if ansible_os_family == 'Debian' else 'httpd' }}"
mariadb_pkg: mariadb-server
mariadb_svc: mariadb
web_root: /var/www/html
EOF

cat > roles/webstack/tasks/main.yml <<'EOF'
---
- name: Update apt cache
  ansible.builtin.apt:
    update_cache: true
  when: ansible_os_family == "Debian"

- name: Install Apache and MariaDB
  ansible.builtin.package:
    name: ["{{ apache_pkg }}", "{{ mariadb_pkg }}"]
    state: present

- name: Start and enable services
  ansible.builtin.service:
    name: "{{ item }}"
    state: started
    enabled: true
  loop: ["{{ apache_pkg }}", "{{ mariadb_svc }}"]
  ignore_errors: "{{ ansible_check_mode }}"

- name: Copy custom index.html
  ansible.builtin.copy:
    src: index.html
    dest: "{{ web_root }}/index.html"
    mode: "0644"
EOF

cat > site-roles.yml <<'EOF'
---
- hosts: webservers
  become: true
  roles:
    - webstack
EOF

ansible-playbook -i inventory.ini site-roles.yml -K

# ---------- WHAT TO SUBMIT ----------
# site.yml (and site-roles.yml), inventory.ini, + screenshot of Step 7 or 8 output
