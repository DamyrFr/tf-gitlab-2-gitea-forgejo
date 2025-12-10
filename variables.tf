variable "gitlab_token" {
  description = "GitLab API token"
  type        = string
  sensitive   = true
}

variable "gitlab_base_url" {
  description = "GitLab instance base URL"
  type        = string
  default     = "https://gitlab.com/api/v4/"
}

variable "gitlab_insecure" {
  description = "Allow insecure TLS connections to GitLab"
  type        = bool
  default     = false
}

variable "gitlab_group_id" {
  description = "GitLab group ID to fetch projects from (leave empty if using personal namespace)"
  type        = string
  default     = ""
}

variable "gitlab_user_id" {
  description = "GitLab user ID for personal namespace (leave empty if using group)"
  type        = string
  default     = ""
}

variable "gitea_mirror_token" {
  description = "Token for Gitea mirror authentication"
  type        = string
  sensitive   = true
}

variable "gitea_username" {
  description = "Gitea username for repository creation"
  type        = string
}
