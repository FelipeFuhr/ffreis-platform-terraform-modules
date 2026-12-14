terraform {
  required_version = ">= 1.5.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

#trivy:ignore:*
module "website" {
  #checkov:skip=CKV_AWS_310:This validate-only fixture exercises a module that manages a single website origin plus an optional API origin; redundant origin failover must be caller-designed.
  #checkov:skip=CKV2_AWS_47:This fixture supplies a caller-managed WAF Web ACL identifier; AMR enforcement belongs to that external WAF policy, not the module wiring test.
  #checkov:skip=CKV_AWS_144:This validate-only fixture does not provision a caller-managed replication destination bucket; CRR is intentionally outside fixture scope.
  #checkov:skip=CKV2_AWS_62:Static website origin buckets in this module do not emit native S3 event notifications by default; integrations are caller-specific.
  source = "../../../modules/cloudfront-website"

  bucket_name                               = "validate-example-static-site-bucket"
  s3_access_logs_bucket_name                = "validate-example-access-logs"
  cloudfront_access_logs_bucket_domain_name = "validate-example-access-logs.s3.amazonaws.com"
  waf_web_acl_id                            = "arn:aws:wafv2:us-east-1:123456789012:global/webacl/example/11111111-1111-1111-1111-111111111111"
  api_gateway_url                           = "https://abc123.execute-api.us-east-1.amazonaws.com"
  api_path_patterns                         = ["/api/*"]

  tags = {
    ManagedBy = "terratest"
  }
}

output "distribution_arn" {
  value = module.website.distribution_arn
}

# Opt-in private_download, exercised in the same fixture as the baseline
# module above so a validate run catches a syntax or type error in either
# shape together. public_key_pem below is a fixture placeholder, never a
# real key — this path is gitleaks-allowlisted (test/fixtures/**) anyway.
#trivy:ignore:*
module "website_with_private_download" {
  #checkov:skip=CKV_AWS_310:This validate-only fixture exercises a module that manages a single website origin plus an optional API origin; redundant origin failover must be caller-designed.
  #checkov:skip=CKV2_AWS_47:AMR enforcement belongs to a caller-managed WAF policy, not the module wiring test; this fixture supplies no WAF Web ACL at all.
  #checkov:skip=CKV_AWS_144:This validate-only fixture does not provision a caller-managed replication destination bucket; CRR is intentionally outside fixture scope.
  #checkov:skip=CKV2_AWS_62:Static website origin buckets in this module do not emit native S3 event notifications by default; integrations are caller-specific.
  source = "../../../modules/cloudfront-website"

  bucket_name                               = "validate-example-private-download-bucket"
  s3_access_logs_bucket_name                = "validate-example-access-logs"
  cloudfront_access_logs_bucket_domain_name = "validate-example-access-logs.s3.amazonaws.com"

  private_download = {
    bucket_arn                  = "arn:aws:s3:::validate-example-private-downloads"
    bucket_regional_domain_name = "validate-example-private-downloads.s3.us-east-1.amazonaws.com"
    path_pattern                = "/downloads/*"
    public_key_pem              = <<-EOT
      -----BEGIN PUBLIC KEY-----
      MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEFIXTUREFIXTUREFIXTUREFIXTUR
      EFIXTUREFIXTUREFIXTUREFIXTUREFIXTUREFIXTUREFIXTUREFIXTUREFIXT==
      -----END PUBLIC KEY-----
    EOT
  }

  tags = {
    ManagedBy = "terratest"
  }
}

output "private_download_key_pair_id" {
  value = module.website_with_private_download.private_download_key_pair_id
}

output "private_download_bucket_policy_statement_json" {
  value = module.website_with_private_download.private_download_bucket_policy_statement_json
}