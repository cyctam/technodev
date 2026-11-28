variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "technodev"
}

variable "lab_role_arn" {
  type        = string
  description = "ARN LabRole Learner Lab"
}

variable "db_name" {
  type    = string
  default = "devopsdb"
}

variable "db_user" {
  type    = string
  default = "devopsadmin"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "alert_email" {
  type        = string
  description = "Email untuk notifikasi SNS"
}