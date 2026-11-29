resource "aws_ecr_repository" "user_api" {
  name                 = "devops/user-api"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_repository" "order_api" {
  name                 = "devops/order-api"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_repository" "notif_worker" {
  name                 = "devops/notif-worker"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_repository" "websocket_api" {
  name                 = "devops/websocket-api"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "terraform_data" "bootstrap_images" {
  triggers_replace = {
    user_api = sha256(
      "${filesha256("../lambda/user-api/app.py")}${filesha256("../lambda/user-api/Dockerfile")}${filesha256("../lambda/user-api/schema.sql")}"
    )
    order_api = sha256(
      "${filesha256("../lambda/order-api/app.py")}${filesha256("../lambda/order-api/Dockerfile")}"
    )
    notif_worker = sha256(
      "${filesha256("../lambda/notification-worker/app.py")}${filesha256("../lambda/notification-worker/Dockerfile")}"
    )
    websocket_api = sha256(
      "${filesha256("../lambda/websocket-api/app.py")}${filesha256("../lambda/websocket-api/Dockerfile")}"
    )
  }

  depends_on = [
    aws_ecr_repository.user_api,
    aws_ecr_repository.order_api,
    aws_ecr_repository.notif_worker,
    aws_ecr_repository.websocket_api
  ]

  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    command     = "bash ../scripts/bootstrap-ecr.sh"

    working_dir = path.module

    environment = {
      AWS_REGION         = "ap-southeast-2"
      ECR_REGISTRY       = "${data.aws_caller_identity.current.account_id}.dkr.ecr.ap-southeast-2.amazonaws.com"
      USER_API_REPO      = aws_ecr_repository.user_api.repository_url
      ORDER_API_REPO     = aws_ecr_repository.order_api.repository_url
      NOTIF_WORKER_REPO  = aws_ecr_repository.notif_worker.repository_url
      WEBSOCKET_API_REPO = aws_ecr_repository.websocket_api.repository_url
    }
  }
}