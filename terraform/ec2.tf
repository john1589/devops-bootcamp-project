module "web_server" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 6.0"

  name          = "devops-web-server"
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.web_instance_type

  subnet_id  = module.my_vpc.public_subnets[0]
  private_ip = "10.0.0.5"

  create_security_group  = false
  vpc_security_group_ids = [aws_security_group.public_sg.id]

  iam_instance_profile = aws_iam_instance_profile.web_profile.name

  associate_public_ip_address = false

  root_block_device = {
    size      = 16
    type      = "gp3"
    encrypted = true
  }


  depends_on = [
    aws_iam_role_policy_attachment.web_ssm_policy,
    aws_iam_role_policy.web_ecr_pull
  ]
}

module "controller" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 6.0"

  name          = "devops-controller"
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.controller_instance_type

  subnet_id  = module.my_vpc.private_subnets[0]
  private_ip = "10.0.0.135"

  create_security_group  = false
  vpc_security_group_ids = [aws_security_group.private_sg.id]

  iam_instance_profile = aws_iam_instance_profile.ssm_profile.name

  associate_public_ip_address = false


  root_block_device = {
    size      = 8
    type      = "gp3"
    encrypted = true
  }

  depends_on = [aws_iam_role_policy_attachment.ssm_policy]
}

resource "aws_eip" "web_eip" {
  domain   = "vpc"
  instance = module.web_server.id

  tags = {
    Name = "devops-web-eip"
  }
}

module "monitoring_server" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 6.0"

  name          = "devops-monitoring-server"
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.monitoring_instance_type

  subnet_id  = module.my_vpc.private_subnets[0]
  private_ip = "10.0.0.136"

  create_security_group  = false
  vpc_security_group_ids = [aws_security_group.private_sg.id]

  iam_instance_profile = aws_iam_instance_profile.ssm_profile.name

  associate_public_ip_address = false

  root_block_device = {
    size      = 16
    type      = "gp3"
    encrypted = true
  }

  depends_on = [aws_iam_role_policy_attachment.ssm_policy]
}
