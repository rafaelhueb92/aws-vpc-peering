module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = var.vpc.ec2_name_tag

  instance_type = "t3.micro"
  monitoring    = true
  subnet_id     = length(var.vpc.private_subnets) > 0 ? aws_subnet.private[0].id : aws_subnet.public[0].id

  user_data = file("${path.module}/user_data.sh")

  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  vpc_security_group_ids   = [aws_security_group.web_sg.id]

}