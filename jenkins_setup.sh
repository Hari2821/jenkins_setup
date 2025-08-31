#!/bin/bash

set -e

echo "-------------------------------"
echo "📦 Updating system packages..."
echo "-------------------------------"
sudo apt update -y
sudo apt upgrade -y

echo "-------------------------------"
echo "☕ Installing Java 17 (required by latest Jenkins)..."
echo "-------------------------------"
sudo apt install -y openjdk-17-jdk

echo "-------------------------------"
echo "📁 Creating Jenkins installation directory..."
echo "-------------------------------"
sudo mkdir -p /opt/jenkins
sudo chown $USER:$USER /opt/jenkins
cd /opt/jenkins

echo "-------------------------------"
echo "⬇️ Downloading latest stable Jenkins WAR..."
echo "-------------------------------"
wget -q https://get.jenkins.io/war-stable/2.452.2/jenkins.war

echo "-------------------------------"
echo "🛠 Creating Jenkins systemd service..."
echo "-------------------------------"
sudo tee /etc/systemd/system/jenkins.service > /dev/null <<EOF
[Unit]
Description=Jenkins WAR Service (manual)
After=network.target

[Service]
User=$USER
WorkingDirectory=/opt/jenkins
ExecStart=/usr/bin/java -jar /opt/jenkins/jenkins.war
SuccessExitStatus=143
TimeoutStopSec=5
Restart=always

[Install]
WantedBy=multi-user.target
EOF

echo "-------------------------------"
echo "🔄 Reloading systemd & starting Jenkins..."
echo "-------------------------------"
sudo systemctl daemon-reexec
sudo systemctl daemon-reload
sudo systemctl enable jenkins
sudo systemctl start jenkins

sleep 5

echo "-------------------------------"
echo "🔍 Jenkins service status:"
echo "-------------------------------"
sudo systemctl status jenkins --no-pager || true

echo "-------------------------------"
echo "🔐 Jenkins Initial Admin Password:"
echo "-------------------------------"
sleep 10  # wait a few more seconds for secrets to generate
sudo cat /opt/jenkins/home/secrets/initialAdminPassword || echo "Still generating... wait 30 seconds then re-run."

echo "-------------------------------"
echo "✅ Jenkins installed successfully!"
echo "🌍 Open in browser: http://<your-server-ip>:8080"
echo "-------------------------------"
