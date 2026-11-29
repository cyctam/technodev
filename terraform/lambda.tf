resource "aws_lambda_function" "user_api" {
  function_name = "devops-user-api"
  role          = aws_iam_role.lambda_role.arn
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.user_api.repository_url}:latest"

  memory_size = 512
  timeout     = 30

  vpc_config {
    subnet_ids = [
      aws_subnet.private_1.id,
      aws_subnet.private_2.id
    ]

    security_group_ids = [
      aws_security_group.sg_lambda.id
    ]
  }

  environment {
    variables = {
      DB_HOST       = aws_db_instance.postgres.address
      DB_PORT       = "5432"
      DB_NAME       = "devopsdb"
      DB_USER       = "devopsadmin"
      DB_PASSWORD   = var.db_password
      DB_SECRET_ARN = aws_secretsmanager_secret.rds_credentials.arn
    }
  }

  depends_on = [terraform_data.bootstrap_images]
}

resource "aws_lambda_function" "order_api" {
  function_name = "devops-order-api"
  role          = aws_iam_role.lambda_role.arn
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.order_api.repository_url}:latest"

  memory_size = 512
  timeout     = 30

  vpc_config {
    subnet_ids = [
      aws_subnet.private_1.id,
      aws_subnet.private_2.id
    ]

    security_group_ids = [
      aws_security_group.sg_lambda.id
    ]
  }

  environment {
    variables = {
      DB_HOST                    = aws_db_instance.postgres.address
      DB_PORT                    = "5432"
      DB_NAME                    = "devopsdb"
      DB_USER                    = "devopsadmin"
      DB_PASSWORD                = var.db_password
      DB_SECRET_ARN              = aws_secretsmanager_secret.rds_credentials.arn
      SQS_ORDER_QUEUE_URL        = aws_sqs_queue.orders.url
      SQS_NOTIFICATION_QUEUE_URL = aws_sqs_queue.notifications.url
    }
  }

  depends_on = [terraform_data.bootstrap_images]
}

resource "aws_lambda_function" "notif_worker" {
  function_name = "devops-notif-worker"
  role          = aws_iam_role.lambda_role.arn
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.notif_worker.repository_url}:latest"

  memory_size = 256
  timeout     = 60

  vpc_config {
    subnet_ids = [
      aws_subnet.private_1.id,
      aws_subnet.private_2.id
    ]

    security_group_ids = [
      aws_security_group.sg_lambda.id
    ]
  }

  environment {
    variables = {
      SQS_NOTIFICATION_QUEUE_URL  = aws_sqs_queue.notifications.url
      SNS_NOTIFICATIONS_TOPIC_ARN = aws_sns_topic.notifications.arn
    }
  }

  depends_on = [terraform_data.bootstrap_images]
}

resource "aws_lambda_function" "websocket_api" {
  function_name = "devops-websocket-api"
  role          = aws_iam_role.lambda_role.arn
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.websocket_api.repository_url}:latest"

  memory_size = 512
  timeout     = 30

  vpc_config {
    subnet_ids = [
      aws_subnet.private_1.id,
      aws_subnet.private_2.id
    ]

    security_group_ids = [
      aws_security_group.sg_lambda.id
    ]
  }

  environment {
    variables = {
      DB_HOST       = aws_db_instance.postgres.address
      DB_PORT       = "5432"
      DB_NAME       = "devopsdb"
      DB_USER       = "devopsadmin"
      DB_PASSWORD   = var.db_password
      DB_SECRET_ARN = aws_secretsmanager_secret.rds_credentials.arn
    }
  }

  depends_on = [terraform_data.bootstrap_images]
}

resource "aws_lambda_event_source_mapping" "notif_worker_sqs" {
  event_source_arn = aws_sqs_queue.notifications.arn
  function_name    = aws_lambda_function.notif_worker.arn
  batch_size       = 10
}