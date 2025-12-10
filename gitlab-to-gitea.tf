# Fetch all projects from either a GitLab group or user (personal namespace)
data "gitlab_group" "source_group" {
  count    = var.gitlab_group_id != "" ? 1 : 0
  group_id = var.gitlab_group_id
}

data "gitlab_user" "source_user" {
  count   = var.gitlab_user_id != "" ? 1 : 0
  user_id = var.gitlab_user_id
}

data "gitlab_projects" "group_projects" {
  count    = var.gitlab_group_id != "" ? 1 : 0
  group_id = var.gitlab_group_id
  archived = false
  order_by = "name"
  sort     = "asc"
}

data "gitlab_projects" "user_projects" {
  count    = var.gitlab_user_id != "" ? 1 : 0
  owned    = true
  archived = false
  order_by = "name"
  sort     = "asc"
}

# Local variables for name sanitization
locals {
  # Combine projects from either group or user source
  all_projects = var.gitlab_group_id != "" ? data.gitlab_projects.group_projects[0].projects : data.gitlab_projects.user_projects[0].projects

  # Sanitize repository names: replace spaces with dashes, lowercase, remove special chars
  sanitized_projects = {
    for project in local.all_projects :
    lower(replace(replace(replace(project.name, " ", "-"), "_", "-"), "/[^a-zA-Z0-9.-]/", "-")) => project
  }
}

# Output the list of projects for visibility
output "gitlab_projects" {
  description = "List of GitLab projects from group or user"
  value = {
    for project in local.all_projects : project.name => {
      id                  = project.id
      name                = project.name
      description         = project.description
      http_url_to_repo    = project.http_url_to_repo
      ssh_url_to_repo     = project.ssh_url_to_repo
      path_with_namespace = project.path_with_namespace
    }
  }
}

# Create Gitea repository mirrors for each GitLab project
resource "gitea_repository" "gitlab_mirrors" {
  for_each = local.sanitized_projects

  username                     = var.gitea_username
  name                         = each.key  # Use sanitized name
  description                  = each.value.description != "" ? "${each.value.description} (mirrored from ${each.value.name})" : "Mirror of ${each.value.path_with_namespace}"
  mirror                       = true
  migration_clone_addresse     = each.value.http_url_to_repo
  migration_service            = "gitlab"
  migration_service_auth_token = var.gitlab_token

  lifecycle {
    prevent_destroy = false
  }
}

# Output the created Gitea repositories
output "gitea_mirrors" {
  description = "List of created Gitea mirror repositories"
  value = {
    for name, repo in gitea_repository.gitlab_mirrors : name => {
      name        = repo.name
      description = repo.description
      clone_url   = repo.html_url
    }
  }
}
