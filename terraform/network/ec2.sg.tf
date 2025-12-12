resource "aws_security_group" "web_sg" {
  name        = "peering-web-server-sg"
  description = "Allow HTTP inbound traffic"
  vpc_id      = aws_vpc.this.id 

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}