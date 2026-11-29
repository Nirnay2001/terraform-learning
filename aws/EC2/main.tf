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
    key_name = aws_key_pair.web.id
    vpc_security_group_ids = [aws_security_group.ssh-access.id]

}


resource "aws_key_pair" "web" {
  public_key = file("/root/.ssh/web.pub")
}

resource "aws_security_group" "ssh-access" {
  name = "ssh-access"
  description = "Allow SSH acess from the Internet"
  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}