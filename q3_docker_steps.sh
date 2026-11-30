#!/usr/bin/env bash
# =====================================================================
# QUESTION 3 - DOCKER + NGINX  (run each STEP one at a time, in order)
# =====================================================================

# ---------- STEP 1: Make sure Docker is installed ----------
docker --version
# If missing:  sudo apt update && sudo apt install -y docker.io && sudo usermod -aG docker $USER
# (then log out and back in, or put "sudo" before every docker command)

# ---------- STEP 2: a) Create a folder with a simple index.html ----------
mkdir -p ~/docker-task && cd ~/docker-task

cat > index.html <<'EOF'
<!DOCTYPE html>
<html>
<head><title>Nginx in Docker</title></head>
<body>
  <h1>Hello from Nginx running in Docker!</h1>
  <p>My first containerised website.</p>
</body>
</html>
EOF

# ---------- STEP 3: b) Write the Dockerfile ----------
cat > Dockerfile <<'EOF'
# Base image
FROM nginx:alpine

# Copy the HTML file into the nginx web folder
COPY index.html /usr/share/nginx/html/

# Expose port 80
EXPOSE 80
EOF

# ---------- STEP 4: c) Build the image ----------
docker build -t my-nginx-site .

# ---------- STEP 5: Confirm the image exists ----------
docker images

# ---------- STEP 6: Run the container (host 8080 -> container 80) ----------
docker run -d --name my-nginx-container -p 8080:80 my-nginx-site

# ---------- STEP 7: Confirm it is running ----------
docker ps

# ---------- STEP 8: Test it ----------
curl http://localhost:8080
# Then open http://localhost:8080 in a browser and TAKE A SCREENSHOT of the page

# ---------- STEP 9 (optional cleanup) ----------
# docker stop my-nginx-container && docker rm my-nginx-container

# ---------- WHAT TO SUBMIT ----------
# Dockerfile, index.html, these commands, and the browser screenshot
