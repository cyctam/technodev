variable "db_password" {
  type      = string
  sensitive = true
}

variable "github_runner_token" {
  type      = string
  sensitive = true
}

variable "github_repo_url" {
  type = string
}

variable "ssh_allowed_cidr" {
  description = "Public IP allowed to SSH into EC2"
  type        = string
}

variable "ec2_public_key" {
  description = "SSH public key for EC2"
  type        = string
}