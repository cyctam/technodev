resource "aws_db_subnet_group" "main" {
  name       = "devops-subnet-group"
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id]
  tags = { Name = "devops-subnet-group" }
}

resource "aws_db_instance" "postgres" {
  identifier             = "devops-db"
  engine                 = "postgres"
  engine_version         = "15.4"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp3"
  db_name                = "devopsdb"
  username               = "devopsadmin"
  password               = var.db_password
  vpc_security_group_ids = [aws_security_group.sg_rds.id]
  db_subnet_group_name   = aws_db_subnet_group.main.name
  multi_az               = false
  publicly_accessible    = false
  skip_final_snapshot    = true
  storage_encrypted      = true
  backup_retention_period = 7
  tags = { Name = "devops-db" }
}