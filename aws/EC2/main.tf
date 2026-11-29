provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "ec2_instance" {
  ami =  "ami-02fffd5f990bcc920"
  instance_type = "t3.micro"
  tags = {
    name = "hello-world"
    description = "create a demo ec2 "
  }
  user_data = <<-EOF
                #!/bin/bash
                sudo apt update
                sudo apt install nginx -y
                sudo systemctl start nginx
                EOF
}