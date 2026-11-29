provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "ec2_instance" {
  ami =  "ami-02fffd5f990bcc920"
  instance_type = "t3.micro"
  tags = {
    Name = "webapp01"
    Description = "create a demo ec2 "
  }
  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y nginx",
      "sudo systemctl enable --now nginx"
    ]
  }

  connection {
    type        = "ssh"
    host        = self.public_ip
    user        = "ubuntu"
    private_key = tls_private_key.web.private_key_pem
  }

    key_name = aws_key_pair.web.id
    vpc_security_group_ids = [aws_security_group.ssh-access.id]

}


resource "tls_private_key" "web" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "web" {
  key_name   = "terraform-web-key"
  public_key = tls_private_key.web.public_key_openssh
}

resource "local_sensitive_file" "private_key" {
  content         = tls_private_key.web.private_key_pem
  filename        = "${path.module}/web.pem"
  file_permission = "0600"
}

resource "aws_security_group" "ssh-access" {
  name = "ssh-access"
  description = "allowSSH log to the ec2 instence"
  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

