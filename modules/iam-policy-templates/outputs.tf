output "readonly_policy_json" {
  description = "IAM policy JSON for the readonly permission tier: Describe/Get/List plus read access to the shared Terraform state and lock tables."
  value       = data.aws_iam_policy_document.readonly.json
}

output "project_write_policy_json" {
  description = "IAM policy JSON for the project-write permission tier: everything in readonly_policy_json, plus write access scoped to this project's own resources (ARN-prefix and resource-tag conditions) and the shared Terraform state/lock tables. Pair this with the fleet-wide permissions boundary -- this document does not itself deny destructive actions."
  value       = data.aws_iam_policy_document.project_write.json
}
