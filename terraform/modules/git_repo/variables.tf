variable "gitlab_parent_group_path" {
  description = "The full path of the Gitlab parent group under gitlab.com, e.g. 'reifnir-public-projects/iac'"
  type        = string
  nullable    = false
}

variable "gitlab_project_name" {
  description = "The name and URI path for the project being managed."
  type        = string
  nullable    = false
}

variable "project_description" {
  description = "An open text description of the Gitlab project, e.g. 'My awesome project'"
  type        = string
  nullable    = false
}

variable "visibility" {
  description = "Visibility of both the GitLab project and its GitHub mirror: 'public' or 'private'"
  type        = string
  nullable    = false

  validation {
    condition     = contains(["public", "private"], var.visibility)
    error_message = "visibility must be either 'public' or 'private'."
  }
}

variable "disable_gitlab_hosted_runners" {
  description = "Override that stops the project's CI jobs from running on GitLab's hosted (instance) runners, leaving only group and project runners to pick them up."
  type        = bool
  nullable    = false
  default     = false
}
