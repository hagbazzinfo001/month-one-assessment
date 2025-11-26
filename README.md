# Terraform AWS Infrastructure Deployment

**Author:** Agbabiaka Owolabi  
**Role:** Cloud & DevOps Engineer | Frontend Developer  
**Date:** Sept 2025

---

<p align="center">
  <img src="https://img.shields.io/badge/Terraform-v1.x-blue?style=for-the-badge" />
  <img src="https://img.shields.io/badge/AWS-Cloud-orange?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Automation-Enabled-brightgreen?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Status-Active-success?style=for-the-badge" />
</p>
This project provisions a full production-grade AWS infrastructure using Terraform. It includes:

- **Custom VPC**
- **Public & private subnets**
- **Internet Gateway & NAT Gateways (HA)**
- **Route tables**
- **Load Balancer (ALB)**
- **Auto Scaling Group (ASG) with Launch Templates**
- **Bastion host**
- **EC2 web servers & database server**
- **Security groups**
- **Dynamic SSH key creation (TLS provider)**
- **User data scripts for automation**
- **Outputs & state management**

---

## Project Structure

```
Altschool_terraform/
├── main.tf
├── variables.tf
├── terraform.tfvars
├── outputs.tf
├── user_data/
│   ├── web_server_setup.sh
│   └── db_server_setup.sh
└── README.md
```

---

## Architecture Overview

Your Terraform configuration deploys:

### **Networking**

- 1 VPC
- 2 public subnets
- 2 private subnets
- Internet Gateway
- 2 NAT Gateways (one per public subnet – HA)
- Public & private route tables

### **Compute Layer**

- Bastion host in public subnet (SSH access)
- EC2 Auto Scaling Group for web servers
- Database server in private subnet

### **Load Balancing**

- Application Load Balancer (ALB) in public subnets
- Target group + listeners

### **Security**

- Security groups for:

  - ALB
  - Web servers
  - Database
  - Bastion host

### **Automation**

- User data installs Nginx or PostgreSQL automatically
- Templatefile function injects dynamic data
- TLS provider generates SSH keys

---

## main.tf (Core of the Project)

`main.tf` contains all infrastructure resources:

### **Providers**

```hcl
terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~>5.0" }
    tls = { source = "hashicorp/tls" }
    local = { source = "hashicorp/local" }
  }
  required_version = ">= 1.2.0"
}

provider "aws" {
  region = var.region
}
```

### **Networking**

- VPC
- Subnets
- Internet Gateway
- NAT Gateways
- Route tables

### **Key Pair Creation (IMPORTANT)**

Terraform generates a key pair automatically:

```hcl
resource "tls_private_key" "terraform_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_file" "private_key" {
  content  = tls_private_key.terraform_key.private_key_pem
  filename = "terraform-key.pem"
}

resource "aws_key_pair" "generated_key" {
  key_name   = "terraform-key"
  public_key = tls_private_key.terraform_key.public_key_openssh
}
```

### **User Data**

Loaded using:

```hcl
locals {
  web_user_data = templatefile("${path.module}/user_data/web_server_setup.sh", {})
  db_user_data  = templatefile("${path.module}/user_data/db_server_setup.sh", {})
}
```

### **Launch Templates + ASG**

Web servers created automatically and attached to ALB.

### **Load Balancer**

Public ALB with target group and listener.

### **Outputs**

- ALB DNS
- Private key path
- Bastion public IP
- Web server ASG name

---

## variables.tf

Defines all input variables used across your project:

```hcl
variable "region" {}
variable "vpc_cidr" {}
variable "public_subnets" { type = list(string) }
variable "private_subnets" { type = list(string) }
variable "instance_type" {}
variable "my_ip" {} # used for SSH access to bastion
variable "key_name" {} # optional
```

---

## terraform.tfvars (User Config)

You will store your values here:

```hcl
region           = "us-east-1"

vpc_cidr         = "10.0.0.0/16"

public_subnets   = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnets  = ["10.0.3.0/24", "10.0.4.0/24"]

instance_type    = "t2.micro"

my_ip            = "0.0.0.0/0" # allow SSH from anywhere (not recommended for production)

key_name         = "" # leave empty to auto-generate key
```

---

## user_data Scripts

### **web_server_setup.sh**

Installs Nginx and starts a basic web app.

### **db_server_setup.sh**

Installs PostgreSQL, initializes the database, opens to internal subnets.

Your version does NOT use passwords — PostgreSQL runs with trust/method-based authentication.

---

## How to Deploy

### **1. Initialize providers**

```
terraform init
```

If lock file mismatch:

```
terraform init -upgrade
```

---

### **2. Validate config**

```
terraform validate
```

---

### **3. Preview infrastructure**

```
terraform plan
```

---

### **4. Apply**

```
terraform apply -auto-approve
```

---

### **5. Get ALB URL**

After apply:

```
terraform output alb_dns
```

Open in browser:

```
http://<ALB-DNS>
```

---

## Destroying the Infrastructure

```
terraform destroy
```

If you get **DependencyViolation** for ALB Security Group:

```
aws ec2 describe-network-interfaces --filters "Name=group-id,Values=<sg-id>"
```

Delete ENIs manually.

---

## Challenges/Troubleshooting

### **Security Group cannot be deleted**

Solution:

```
aws ec2 delete-network-interface --network-interface-id eni-xxxx
```

### **curl [http://localhost](http://localhost) fails**

EC2 is in a _private subnet_, only ALB can access it.

### **User data not running**

Check:

```
/var/log/cloud-init.log
```

### **SSH not working**

Make sure:

- Bastion is in public subnet
- Security group allows port 22
- Use correct key:

```
chmod 400 terraform-key.pem
ssh -i terraform-key.pem ec2-user@<bastion-ip>
```

---

## Final Notes

This project demonstrates:

- Real-world VPC design
- Scalability with ALB + ASG
- Secure subnet architecture
- Automated provisioning with user data
- Managed SSH key generation
- Fully reproducible IaC deployment

Perfect for cloud engineering assessments or production-level deployment templates.

---

Thanks for reading, Don't forget to follow for more...........
