# terraform.tfvars

# AWS Region
region = "us-east-1"

# EC2 Instance types
bastion_instance_type = "t3.micro"
web_instance_type     = "t3.micro"
db_instance_type      = "t3.small"

# existing EC2 key pair name (must exist in your AWS account)
key_name = "techcorp_key"   # Replace with your actual EC2 key pair name
 
