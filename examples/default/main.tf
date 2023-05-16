module "utils" {
  source  = "cloudposse/utils/aws"
  version = "1.1.0"
}

module "label_s3_bucket" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  namespace   = var.namespace
  stage       = var.stage
  environment = module.utils.region_az_alt_code_maps.to_short["us-east-1"]
  name        = "aws-cloudfront"
  label_order = ["namespace", "stage", "name", "attributes", "environment"]
}

module "s3_bucket" {
  source  = "cloudposse/s3-bucket/aws"
  version = "3.0.0"

  # Feature flags
  # versioning_enabled = false

  # Object access and permissions
  # source_policy_documents = try([each.value.bucket_policy], [])

  # Lifecycle configurations
  # force_destroy = try(each.value.force_destroy, false)

  context = module.label_s3_bucket.context
}

module "main" {
  source = "../.."
  origins = {
    "example" = {
      name   = "hello-world"
      domain = module.s3_bucket.bucket_regional_domain_name
    }
  }
  default_cache_behavior = {
    origin_id = "hello-world"
  }
}
