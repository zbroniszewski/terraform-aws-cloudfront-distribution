package test

import (
	"fmt"
	http_helper "github.com/gruntwork-io/terratest/modules/http-helper"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"testing"
	"time"
)

func TestTerraformS3OriginExample(t *testing.T) {
	t.Parallel()

	// Given:
	// -- CloudFront distribution
	// -- S3 bucket origin with index.html file containing "Hello, World!"
	// -- Origin Access Control between CloudFront distribution and S3 bucket
	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/s3-origin",
		VarFiles:     []string{"example.tfvars"},
		NoColor:      true,
	})

	defer terraform.Destroy(t, terraformOptions)

	// When: Resources are created
	terraform.InitAndApply(t, terraformOptions)

	// Then: A request to the CloudFront distribution should return "Hello, World!"
	domain_name := terraform.Output(t, terraformOptions, "domain_name")
	url := fmt.Sprintf("https://%s/", domain_name)
	http_helper.HttpGetWithRetry(t, url, nil, 200, "Hello, World!", 30, 5*time.Second)
}
