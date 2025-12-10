terraform {
  required_providers {
    gitea = {
      source = "go-gitea/gitea"
      version = "0.6.0"
    }
    gitlab = {
      source = "gitlabhq/gitlab"
      version = "~> 17.0"
    }
  }
}

provider "gitea" {
  base_url = "https://xxxxx"
  token    = "xxxx"
  insecure = true
}

provider "gitlab" {
  token    = "glpat-yyyyyy"
  base_url = "https://xxxx"
  insecure = true
}
