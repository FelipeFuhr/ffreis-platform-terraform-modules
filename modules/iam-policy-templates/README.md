# iam-policy-templates

Shared IAM policy templates, one per project. Today every repo in the fleet
either shares one `platform-admin` AdministratorAccess-equivalent role, or
hand-rolls its own IAM policy JSON -- which is exactly how the inconsistency
across repos happened. This module gives every project a single shared place
to get its IAM policy document from, instead of copy-pasting JSON.

It emits two policy-document outputs, both as JSON meant to be passed straight
into `modules/iam-role`'s `inline_policies` map:

- `readonly_policy_json` -- Describe/Get/List metadata (cannot be scoped to a
  resource or a tag; AWS has no resource-level permissions for most of these
  actions) plus read access to the shared Terraform state backend and lock
  table.
- `project_write_policy_json` -- everything in `readonly_policy_json`, plus
  write access scoped to this project's own resources. Scoped two ways,
  because no single mechanism covers every service: ARN-prefix for resources
  named `${var.project}-*` by the fleet's naming convention, and
  `aws:ResourceTag/Project` / `aws:RequestTag/Project` conditions for write
  APIs that support resource-tag conditions, backed by the `Project` tag the
  shared tagging module (`modules/tagging`) stamps on every resource.

Genuinely destructive, unscopable actions (`s3:DeleteBucket`,
`dynamodb:DeleteTable`, `iam:DeleteRole`, ...) are **not** denied by either
tier here -- that is the fleet-wide permissions boundary's job, enforced once
there instead of copy-pasted into every project's policy.

## Usage

```hcl
module "policy" {
  source = "git::https://github.com/FelipeFuhr/ffreis-platform-terraform-modules.git//modules/iam-policy-templates?ref=v2.18.0"

  project = "flemming"
}

module "role" {
  source = "git::https://github.com/FelipeFuhr/ffreis-platform-terraform-modules.git//modules/iam-role?ref=v2.18.0"

  name               = "flemming-terraform-apply"
  assume_role_policy = data.aws_iam_policy_document.trust.json

  inline_policies = {
    "project-write" = module.policy.project_write_policy_json
  }
}
```

A role that should only read state and describe resources -- e.g. a CI job
that just runs `terraform plan` -- takes the readonly tier instead:

```hcl
  inline_policies = {
    "readonly" = module.policy.readonly_policy_json
  }
```

## Caveat: not every service is resource- or tag-scopable

The `project_write_policy_json` tier's `WriteOwnTaggedResources` statement
(see the comment on that statement in `main.tf`) only covers services whose
mutate/delete APIs support the `aws:ResourceTag` condition key --
`ec2:*`, `sns:*`, `sqs:*` here. CloudFront, ACM, and Route53 write actions
mostly require `Resource: "*"` with no resource-level permissions at all, so
they are **not** included in either tier. A project that needs to write to
one of those services must grant it separately, unscoped, at `Resource: "*"`
-- an honest, documented gap rather than something papered over here.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.project_write](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.readonly](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_project"></a> [project](#input\_project) | Project slug used for ARN-prefix scoping (e.g. "flemming"). Must match the Project tag the shared tagging module (modules/tagging) stamps on this project's resources — resource-tag conditions below depend on that tag key matching exactly. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_project_write_policy_json"></a> [project\_write\_policy\_json](#output\_project\_write\_policy\_json) | IAM policy JSON for the project-write permission tier: everything in readonly\_policy\_json, plus write access scoped to this project's own resources (ARN-prefix and resource-tag conditions) and the shared Terraform state/lock tables. Pair this with the fleet-wide permissions boundary -- this document does not itself deny destructive actions. |
| <a name="output_readonly_policy_json"></a> [readonly\_policy\_json](#output\_readonly\_policy\_json) | IAM policy JSON for the readonly permission tier: Describe/Get/List plus read access to the shared Terraform state and lock tables. |
<!-- END_TF_DOCS -->
