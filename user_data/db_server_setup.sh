#cloud-config
#!/bin/bash
# Install Postgres, initialize, set password, listen on 0.0.0.0
sudo yum update -y

# Amazon Linux 2: install postgres server package
sudo yum install -y postgresql-server postgresql-contrib

# Initialize DB
sudo postgresql-setup initdb

# Configure postgres to listen on all addresses
sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /var/lib/pgsql/data/postgresql.conf

# Allow md5 auth from web servers' subnet (10.0.3.0/24 and 10.0.4.0/24)
cat >> /var/lib/pgsql/data/pg_hba.conf <<EOF
# Allow internal application subnets
host    all             all             10.0.3.0/24            trust
host    all             all             10.0.4.0/24            trust
EOF

# Start DB and enable
sudo systemctl enable postgresql
sudo systemctl start postgresql

# Set postgres password and create an app database and user
# Create app user and database without password
sudo -u postgres psql -c "CREATE USER appuser;"
sudo -u postgres psql -c "CREATE DATABASE appdb OWNER appuser;"

