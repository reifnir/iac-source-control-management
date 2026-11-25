# Projections of each project's automation-access list, for OIDC trust.
# Published in outputs.tf and read through terraform_remote_state by the
# aws-automation-identity project, which grants each project OIDC access to
# the AWS accounts it lists.

locals {
  # Full project path => what OIDC trust policies need to identify the project.
  automation_projects = {
    for key, repo in local.git_repos : module.git_repo[key].gitlab_project_path_with_namespace => {
      project_id                       = module.git_repo[key].gitlab_project_id
      default_branch                   = module.git_repo[key].gitlab_default_branch
      ci_id_token_sub_claim_components = module.git_repo[key].gitlab_ci_id_token_sub_claim_components
      visibility                       = repo.visibility
      automation_access                = sort(repo.automation_access)
    }
  }

  # Every account named anywhere in the config.
  automation_accounts = sort(distinct(flatten([
    for project in values(local.automation_projects) : project.automation_access
  ])))
}
