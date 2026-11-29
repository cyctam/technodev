resource "aws_instance" "runner_1" {
  ami                    = "ami-0759f51a9e9249715" 
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_1.id
  vpc_security_group_ids = [aws_security_group.sg_runners.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_runner_profile.name
  tags                   = { Name = "devops-runner-01" }
}

resource "aws_instance" "runner_2" {
  ami                    = "ami-0759f51a9e9249715"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_2.id
  vpc_security_group_ids = [aws_security_group.sg_runners.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_runner_profile.name
  tags                   = { Name = "devops-runner-02" }
}