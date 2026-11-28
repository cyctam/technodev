output "ecr_repository_urls" {
  value = { for k, v in aws_ecr_repository.lambda : k => v.repository_url }
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.endpoint
}

output "rds_address" {
  value = aws_db_instance.postgres.address
}

output "rds_port" {
  value = aws_db_instance.postgres.port
}

output "sqs_orders_queue_url" {
  value = aws_sqs_queue.orders.url
}

output "sqs_notifications_queue_url" {
  value = aws_sqs_queue.notifications.url
}

output "sqs_dlq_url" {
  value = aws_sqs_queue.dlq.url
}

output "sns_notifications_topic_arn" {
  value = aws_sns_topic.notifications.arn
}

output "sns_alerts_topic_arn" {
  value = aws_sns_topic.alerts.arn
}

output "lambda_function_names" {
  value = { for k, v in aws_lambda_function.services : k => v.function_name }
}

output "lambda_invoke_arns" {
  value = { for k, v in aws_lambda_function.services : k => v.invoke_arn }
}

output "api_gateway_invoke_url" {
  value = aws_api_gateway_stage.prod.invoke_url
}

output "api_gateway_id" {
  value = aws_api_gateway_rest_api.main.id
}

output "cognito_user_pool_id" {
  value = aws_cognito_user_pool.main.id
}

output "cognito_client_id" {
  value = aws_cognito_user_pool_client.frontend.id
}

output "cognito_user_pool_endpoint" {
  value = aws_cognito_user_pool.main.endpoint
}