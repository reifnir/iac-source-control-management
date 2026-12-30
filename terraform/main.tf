locals {
  private_repos = {
    "reifnir-private-projects" = {
      "ebook-to-audiobook" = {
        "description"       = "A project to manage generating audiobooks from ebooks, and the automation around them (for personal use only, not for distribution)"
        "automation-access" = ["Reifnir-Prod"]
      }
      "media-center" = {
        "description" = "A project to manage my media library, and the automation around it"
        # Only run jobs on my own runners, never on GitLab's hosted ones
        "disable-gitlab-hosted-runners" = true
      }
    }
  }
  public_repos = {
    "reifnir-public-projects" = {
      "ai-settings" = {
        "description"       = "A project to manage my AI settings, and the automation around them"
        "automation-access" = ["Reifnir-Prod"]
      }
      "great-books-of-the-western-world" = {
        "description" = "A project to manage tracking my progress through the Great Books of the Western World series, and the automation around them"
      }
      "local-llm" = {
        "description"       = "A project to manage the local LLMs that I run on my own hardware, and the automation around them"
        "automation-access" = ["Reifnir-Prod"]
      }
    }

    "reifnir-public-projects/iac" = {
      "aws-automation-identity" = {
        "description"       = "Manages the AWS identity that we'll use for automation jobs"
        "automation-access" = ["Reifnir-Delivery"]
      }
      "dns" = {
        "description" = "Need a place to manage DNS zones and more-stable DNS records like email, etc"
      }
      "github-fiddling" = {
        "description" = "I have a lot more experience with GitLab automation than GitHub, so I need a project to use as a sandbox for learning."
      }
      "gitlab-runner-local" = {
        "description" = "Don't want to pay for more minutes on the included runners, so making it easier to run one locally while I'm fiddling."
      }
      "job-templates" = {
        "description"       = "Job templates for Gitlab initially, but GitHub later if I need to run some automation there at some point"
        "automation-access" = ["Reifnir-Root", "Reifnir-Delivery"]
      }
      "source-control-management" = {
        "description"       = "Need a project to manage creating and syncing repos across Gitlab and GitHub, and the tedious work of setting default properties, etc"
        "automation-access" = ["Reifnir-Delivery"]
      }
      "terraform-state" = {
        "description"       = "Need a place to store terraform state, so have to bootstrap it somewhere"
        "automation-access" = ["Reifnir-Delivery"]
      }
    }

    "reifnir-public-projects/iac/aws-organization" = {
      "aws-access-management" = {
        "description" = "Need a project to declaratively manage AWS IAM Identity Center users and permission set assignments"
        # Still need access to root until I can move the state
        "automation-access" = ["Reifnir-Delivery"]
      }
      "org-build-out" = {
        "description"       = "Place to manage the overall deployment and progress in setting up my AWS org (with a few shortcuts for cost savings reasons)"
        "automation-access" = ["Reifnir-Delivery"]
      }
    }
  }

  # Flatten the nested visibility -> group -> project structure into a single
  # map keyed by the full project path, suitable for use with for_each.
  git_repos = merge(flatten([
    for visibility, repos in {
      public  = local.public_repos
      private = local.private_repos
      } : [
      for group_path, projects in repos : {
        for project_name, project in projects :
        "${group_path}/${project_name}" => {
          gitlab_parent_group_path      = group_path
          gitlab_project_name           = project_name
          project_description           = project.description
          visibility                    = visibility
          disable_gitlab_hosted_runners = lookup(project, "disable-gitlab-hosted-runners", false)
          # Not used by the git_repo module; published in outputs.tf for the
          # aws-automation-identity project to grant OIDC access from.
          automation_access = lookup(project, "automation-access", [])
        }
      }
    ]
  ])...)
}

module "git_repo" {
  source   = "./modules/git_repo"
  for_each = local.git_repos

  gitlab_parent_group_path      = each.value.gitlab_parent_group_path
  gitlab_project_name           = each.value.gitlab_project_name
  project_description           = each.value.project_description
  visibility                    = each.value.visibility
  disable_gitlab_hosted_runners = each.value.disable_gitlab_hosted_runners
}
