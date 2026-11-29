data "aws_ssm_parameter" "al2_ami" {
  name = "/aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2"
}

resource "aws_key_pair" "runner_key" {
  key_name   = "devops-runner-key"
  public_key = var.ec2_public_key
}

resource "aws_instance" "runner_1" {
  ami                         = data.aws_ssm_parameter.al2_ami.value
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_1.id
  associate_public_ip_address = true
  key_name                    = aws_key_pair.runner_key.key_name

  vpc_security_group_ids = [aws_security_group.sg_runners.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_runner_profile.name

  tags = {
    Name = "devops-runner"
  }
}