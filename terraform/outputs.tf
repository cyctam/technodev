output "rest_api_url" {
  value = aws_apigatewayv2_stage.rest_stage.invoke_url
}

output "websocket_api_url" {
  value = "${replace(aws_apigatewayv2_stage.ws_stage.invoke_url, "https:", "wss:")}"
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.address
}

output "ecr_repository_urls" {
  value = {
    user_api      = aws_ecr_repository.user_api.repository_url
    order_api     = aws_ecr_repository.order_api.repository_url
    notif_worker  = aws_ecr_repository.notif_worker.repository_url
    websocket_api = aws_ecr_repository.websocket_api.repository_url
  }
}

output "lambda_function_names" {
  value = {
    user_api      = aws_lambda_function.user_api.function_name
    order_api     = aws_lambda_function.order_api.function_name
    notif_worker  = aws_lambda_function.notif_worker.function_name
    websocket_api = aws_lambda_function.websocket_api.function_name
  }
}

output "cognito_client_id" {
  value = aws_cognito_user_pool_client.spa.id
}

output "cognito_user_pool_id" {
  value = aws_cognito_user_pool.main.id
}

output "sqs_queues" {
  value = {
    orders      = aws_sqs_queue.orders.url
    notifications = aws_sqs_queue.notifications.url
    dlq         = aws_sqs_queue.dlq.url
  }
}

output "sns_topics" {
  value = {
    notifications = aws_sns_topic.notifications.arn
    alerts        = aws_sns_topic.alerts.arn
  }
}