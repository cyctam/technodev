locals {
  lambda_services = ["user-api", "order-api", "notif-worker", "websocket-api"]
}

resource "aws_ecr_repository" "lambda" {
  for_each             = toset(local.lambda_services)
  name                 = "${var.project_name}/${each.key}"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration { scan_on_push = true }
}