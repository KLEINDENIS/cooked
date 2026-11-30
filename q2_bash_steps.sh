#!/usr/bin/env bash
# =====================================================================
# QUESTION 2 - BASH SCRIPT + CRON  (run each STEP one at a time, in order)
# =====================================================================

# ---------- STEP 1: Create a working folder ----------
mkdir -p ~/monitor-task && cd ~/monitor-task

# ---------- STEP 2: Create the script (monitor.sh) ----------
cat > monitor.sh <<'EOF'
#!/usr/bin/env bash
# monitor.sh - scans for world-writable files, checks Apache, logs CPU/RAM
# Usage: ./monitor.sh [directory]    (default: /var/www/html)

SCAN_DIR="${1:-/var/www/html}"
LOG_DIR="$HOME/monitor-task/logs"
mkdir -p "$LOG_DIR"

PERM_LOG="$LOG_DIR/permissions.log"
SERVICE_LOG="$LOG_DIR/service.log"
RESOURCE_LOG="$LOG_DIR/resources.log"

# Helper: write a timestamped line to a log file
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $2" >> "$1"; }

# (i) Scan for world-writable (e.g. chmod 777) files and log name + permissions
log "$PERM_LOG" "--- Scanning $SCAN_DIR ---"
COUNT=0
while IFS= read -r line; do
    log "$PERM_LOG" "WORLD-WRITABLE: $line"
    COUNT=$((COUNT+1))
done < <(find "$SCAN_DIR" -type f -perm -0002 -printf '%p (permissions: %m)\n' 2>/dev/null)
[ "$COUNT" -eq 0 ] && log "$PERM_LOG" "No world-writable files found."

# (ii) Check Apache; restart and log if it is not running
if systemctl list-unit-files | grep -q '^apache2.service'; then SVC=apache2; else SVC=httpd; fi
if systemctl is-active --quiet "$SVC"; then
    log "$SERVICE_LOG" "OK: $SVC is running."
else
    log "$SERVICE_LOG" "WARNING: $SVC is not running. Restarting..."
    if systemctl restart "$SVC"; then
        log "$SERVICE_LOG" "ACTION: $SVC restarted successfully."
    else
        log "$SERVICE_LOG" "ERROR: could not restart $SVC."
    fi
fi

# (iii) Log current CPU and RAM usage
CPU=$(vmstat 1 2 | tail -1 | awk '{print 100-$15}')
RAM=$(free -m | awk '/^Mem:/ {printf "%d/%d MB (%.1f%%)", $3, $2, $3*100/$2}')
log "$RESOURCE_LOG" "CPU: ${CPU}% | RAM: ${RAM}"
EOF

# ---------- STEP 3: Make it executable ----------
chmod +x monitor.sh

# ---------- STEP 4: Create test files (some with 777) ----------
mkdir -p ~/testweb
touch ~/testweb/index.html ~/testweb/upload.php ~/testweb/config.php
chmod 644 ~/testweb/index.html
chmod 777 ~/testweb/upload.php ~/testweb/config.php
ls -l ~/testweb

# ---------- STEP 5: Run the script (needs sudo so it can restart Apache) ----------
sudo ./monitor.sh ~/testweb

# ---------- STEP 6: Show the sample output/logs - take a screenshot ----------
cat logs/permissions.log
cat logs/service.log
cat logs/resources.log

# ---------- STEP 7 (optional test): stop Apache and see the script restart it ----------
sudo systemctl stop apache2
sudo ./monitor.sh ~/testweb
cat logs/service.log

# ---------- STEP 8: Schedule with cron - every 10 minutes ----------
(sudo crontab -l 2>/dev/null; echo "*/10 * * * * $HOME/monitor-task/monitor.sh /var/www/html") | sudo crontab -

# ---------- STEP 9: Show the crontab entry - take a screenshot ----------
sudo crontab -l

# ---------- WHAT TO SUBMIT ----------
# monitor.sh, screenshot/copy of the logs, and the crontab line:
#   */10 * * * * /home/<you>/monitor-task/monitor.sh /var/www/html
