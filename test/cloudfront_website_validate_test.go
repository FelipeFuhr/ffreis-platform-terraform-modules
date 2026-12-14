package test

import (
	"path/filepath"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	test_structure "github.com/gruntwork-io/terratest/modules/test-structure"
)

// TestCloudFrontWebsiteModuleValidate validates two module instances in the
// same fixture: the baseline shape every existing caller already has, and the
// opt-in `private_download` shape. The module's `response_headers_policy_id`
// data source resolves against a live AWS-managed policy, so `terraform plan`
// is not offline-safe here the way it is for modules without that lookup —
// `validate` is the deepest check this module can run without credentials,
// and it still catches a type or syntax error in either shape.
func TestCloudFrontWebsiteModuleValidate(t *testing.T) {
	t.Parallel()

	fixtureDir := test_structure.CopyTerraformFolderToTemp(t, "..", filepath.Join("test", "fixtures", "cloudfront-website-validate"))
	terraformOptions := terraformOptions(t, &terraform.Options{
		TerraformDir: fixtureDir,
	})

	terraform.InitAndValidate(t, terraformOptions)
}
