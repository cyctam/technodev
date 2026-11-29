
resource "aws_secretsmanager_secret" "rds_credentials" {
  name = "devops/rds-credentials"

  tags = {
    Name = "devops-rds-credentials"
  }
}

resource "aws_secretsmanager_secret_version" "rds_credentials" {
  secret_id = aws_secretsmanager_secret.rds_credentials.id

  secret_string = jsonencode({
    host     = aws_db_instance.postgres.address
    port     = 5432
    dbname   = "devopsdb"
    username = "devopsadmin"
    password = var.db_password
  })
}
