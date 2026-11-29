resource "aws_cognito_user_pool" "main" {
  name                     = "devops-user-pool"
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]
  password_policy {
    minimum_length    = 8
    require_uppercase = true
    require_lowercase = true
    require_numbers   = true
  }
}

resource "aws_cognito_user_pool_client" "spa" {
  name                         = "devops-spa-client"
  user_pool_id                 = aws_cognito_user_pool.main.id
  generate_secret              = false
  allowed_oauth_flows          = ["implicit"]
  allowed_oauth_scopes         = ["openid", "email", "profile"]
  supported_identity_providers = ["COGNITO"]
  callback_urls                = ["https://example.com"]
  logout_urls                  = ["https://example.com"]
}

resource "aws_cognito_user_pool_domain" "main" {
  domain       = "devops-auth"
  user_pool_id = aws_cognito_user_pool.main.id
}