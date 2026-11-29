resource "aws_sns_topic" "notifications" {
  name = "devops-notifications"
}

resource "aws_sns_topic" "alerts" {
  name = "devops-alerts"
}

resource "aws_sns_topic_subscription" "email_notif" {
  topic_arn = aws_sns_topic.notifications.arn
  protocol  = "email"
  endpoint  = "pradana.handi@gmail.com"
}

resource "aws_sns_topic_subscription" "email_alert" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = "pradana.handi@gmail.com"
}