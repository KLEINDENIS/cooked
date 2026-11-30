# =====================================================================
# SSH INTO YOUR VM FROM POWERSHELL  (run each STEP one at a time, in order)
# Replace the values in STEP 1 with your own details.
# The IP below (172.16.9.195) is what appears handwritten on your exam paper -
# confirm it is your VM's address.
# =====================================================================

# ---------- STEP 1: Set your VM details (edit these) ----------
$VM_IP   = "172.16.9.195"
$VM_USER = "your_username"        # the Linux username on the VM

# ---------- STEP 2: Check that the OpenSSH client is installed ----------
ssh -V
# If you get "ssh is not recognized", install it (run PowerShell as Administrator):
# Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Client*'
# Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0

# ---------- STEP 3: Check the VM is reachable on the network ----------
Test-Connection $VM_IP -Count 2

# ---------- STEP 4: Check the SSH port (22) is open ----------
Test-NetConnection $VM_IP -Port 22
# TcpTestSucceeded : True  means you are good to go

# ---------- STEP 5: Connect to the VM ----------
ssh "$VM_USER@$VM_IP"
# First time: type  yes  to accept the fingerprint, then enter the VM password.
# You are now inside the VM. The next steps (6-7) run INSIDE the VM:
#   whoami
#   hostname
#   ip a

# ---------- STEP 6: Leave the VM when done ----------
# (type this inside the VM)
exit

# ---------- STEP 7 (OPTIONAL): Log in without a password using an SSH key ----------
# 7a. Create a key pair (press Enter for all prompts)
ssh-keygen -t ed25519

# 7b. Copy the public key to the VM (asks for the password one last time)
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh "$VM_USER@$VM_IP" "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys"

# 7c. Test - should log in with no password
ssh "$VM_USER@$VM_IP"

# ---------- STEP 8: Upload the exam step files from Windows to the VM ----------
# Run these in PowerShell on your Windows machine (NOT inside the VM).
# Change the path to wherever you downloaded the files.
scp "$HOME\Downloads\q1_ansible_steps.sh" "$VM_USER@${VM_IP}:~/"
scp "$HOME\Downloads\q2_bash_steps.sh"    "$VM_USER@${VM_IP}:~/"
scp "$HOME\Downloads\q3_docker_steps.sh"  "$VM_USER@${VM_IP}:~/"

# ---------- STEP 9: Run a command on the VM without opening a session ----------
ssh "$VM_USER@$VM_IP" "ls -l ~"

# ---------- STEP 10: Download results back (e.g. logs) to Windows ----------
scp "$VM_USER@${VM_IP}:~/monitor-task/logs/*" "$HOME\Desktop\"

# =====================================================================
# TROUBLESHOOTING
# =====================================================================
# "Connection timed out"  -> wrong IP, VM is off, or you are not on the same network/VPN.
# "Connection refused"    -> SSH server is not running on the VM. On the VM console run:
#       sudo apt update && sudo apt install -y openssh-server
#       sudo systemctl enable --now ssh
# "Permission denied"     -> wrong username or password.
# "Host key changed"      -> run:  ssh-keygen -R 172.16.9.195   then connect again.
