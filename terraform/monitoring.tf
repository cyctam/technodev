resource "aws_cloudwatch_log_group" "vpc_flowlogs" {
  name = "/aws/vpc/devops-vpc/flowlogs"
}

resource "aws_flow_log" "main" {
  iam_role_arn    = aws_iam_role.flow_log_role.arn
  log_destination = aws_cloudwatch_log_group.vpc_flowlogs.arn
  traffic_type    = "ALL"
  vpc_id          = aws_vpc.main.id
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "devops-dashboard"
  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric"
        x    = 0, y = 0, width = 12, height = 6
        properties = {
          metrics = [["AWS/Lambda", "Invocations", "FunctionName", "devops-user-api"]]
          period  = 300
          stat    = "Sum"
          region  = "ap-southeast-2"
          title   = "Lambda Invocations"
        }
      },
      {
        type = "metric"
        x    = 12, y = 0, width = 12, height = 6
        properties = {
          metrics = [["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", "devops-db"]]
          period  = 300
          stat    = "Average"
          region  = "ap-southeast-2"
          title   = "RDS CPU Utilization"
        }
      },
      {
        type = "metric"
        x    = 0, y = 6, width = 12, height = 6
        properties = {
          metrics = [["AWS/SQS", "ApproximateNumberOfMessagesVisible", "QueueName", "devops-orders-queue"]]
          period  = 300
          stat    = "Average"
          region  = "ap-southeast-2"
          title   = "SQS Queue Depth"
        }
      }
    ]
  })
}