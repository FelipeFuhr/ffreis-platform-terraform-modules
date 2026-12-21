variable "project" {
  description = "Project slug used for ARN-prefix scoping (e.g. \"flemming\"). Must match the Project tag the shared tagging module (modules/tagging) stamps on this project's resources — resource-tag conditions below depend on that tag key matching exactly."
  type        = string
}
