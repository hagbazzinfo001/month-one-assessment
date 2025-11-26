#cloud-config
#!/bin/bash
# Install Apache, enable, and create simple index showing instance id
set -e

sudo yum update -y
sudo yum install -y httpd

systemctl enable httpd
systemctl start httpd

INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id || echo "unknown")

cat > /var/www/html/index.html <<'EOF'
<html>
  <head><title>TechCorp Web</title></head>
  <body>
    <h1>TechCorp Web Server</h1>
    <p>Instance ID: $INSTANCE_ID</p>
    <p>Served by: $(hostname)</p>
  </body>
</html>
EOF

 # ensure permissions
chown -R apache:apache /var/www/html || true
chmod 644 /var/www/html/index.html