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