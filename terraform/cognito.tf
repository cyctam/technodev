resource "aws_cognito_user_pool" "main" {
  name = "${var.project_name}-user-pool"
}

resource "aws_cognito_user_pool_client" "frontend" {
  name         = "${var.project_name}-client"
  user_pool_id = aws_cognito_user_pool.main.id
  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH"
  ]
}