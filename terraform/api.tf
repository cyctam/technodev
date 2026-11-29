resource "aws_apigatewayv2_api" "rest_api" {
  name          = "devops-api"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "user_api_integration" {
  api_id                 = aws_apigatewayv2_api.rest_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.user_api.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "user_api_route" {
  api_id    = aws_apigatewayv2_api.rest_api.id
  route_key = "ANY /users/{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.user_api_integration.id}"
}

resource "aws_apigatewayv2_integration" "order_api_integration" {
  api_id                 = aws_apigatewayv2_api.rest_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.order_api.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "order_api_route" {
  api_id    = aws_apigatewayv2_api.rest_api.id
  route_key = "ANY /orders/{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.order_api_integration.id}"
}

resource "aws_apigatewayv2_route" "order_api_root_route" {
  api_id    = aws_apigatewayv2_api.rest_api.id
  route_key = "ANY /orders"
  target    = "integrations/${aws_apigatewayv2_integration.order_api_integration.id}"
}

resource "aws_apigatewayv2_deployment" "rest_deployment" {
  api_id = aws_apigatewayv2_api.rest_api.id
  triggers = {
    redeployment = sha1(jsonencode([
      aws_apigatewayv2_route.user_api_route.id,
      aws_apigatewayv2_route.order_api_route.id,
      aws_apigatewayv2_route.order_api_root_route.id
    ]))
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_apigatewayv2_stage" "rest_stage" {
  api_id        = aws_apigatewayv2_api.rest_api.id
  name          = "prod"
  deployment_id = aws_apigatewayv2_deployment.rest_deployment.id
}

resource "aws_lambda_permission" "rest_api_user" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.user_api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.rest_api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "rest_api_order" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.order_api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.rest_api.execution_arn}/*/*"
}

resource "aws_apigatewayv2_api" "ws_api" {
  name                       = "devops-ws-api"
  protocol_type              = "WEBSOCKET"
  route_selection_expression = "$request.body.action"
}

resource "aws_apigatewayv2_integration" "ws_integration" {
  api_id                 = aws_apigatewayv2_api.ws_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.websocket_api.invoke_arn
}

resource "aws_apigatewayv2_route" "ws_connect" {
  api_id    = aws_apigatewayv2_api.ws_api.id
  route_key = "$connect"
  target    = "integrations/${aws_apigatewayv2_integration.ws_integration.id}"
}

resource "aws_apigatewayv2_route" "ws_disconnect" {
  api_id    = aws_apigatewayv2_api.ws_api.id
  route_key = "$disconnect"
  target    = "integrations/${aws_apigatewayv2_integration.ws_integration.id}"
}

resource "aws_apigatewayv2_route" "ws_default" {
  api_id    = aws_apigatewayv2_api.ws_api.id
  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.ws_integration.id}"
}

resource "aws_apigatewayv2_deployment" "ws_deployment" {
  api_id = aws_apigatewayv2_api.ws_api.id
  triggers = {
    redeployment = sha1(jsonencode([
      aws_apigatewayv2_route.ws_connect.id,
      aws_apigatewayv2_route.ws_disconnect.id,
      aws_apigatewayv2_route.ws_default.id
    ]))
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_apigatewayv2_stage" "ws_stage" {
  api_id        = aws_apigatewayv2_api.ws_api.id
  name          = "prod"
  deployment_id = aws_apigatewayv2_deployment.ws_deployment.id
}

resource "aws_lambda_permission" "ws_api" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.websocket_api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.ws_api.execution_arn}/*/*"
}