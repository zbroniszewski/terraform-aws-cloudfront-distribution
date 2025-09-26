locals {
  enabled                            = module.this.enabled
  comment                            = var.comment != null ? var.comment : module.this.id
  use_default_cloudfront_certificate = var.acm_certificate_arn == null
  minimum_protocol_version           = var.minimum_protocol_version != null ? var.minimum_protocol_version : "TLSv1.2_2021"
  use_logging                        = var.logging_config != null && var.logging_config.enabled
  cloudfront_function_associations = merge({
    for key, association in var.default_behavior.function_associations : "default-${key}" => association
    }, {
    for idx, association in flatten([
      for behavior in var.behaviors : [
        for event_type, association in behavior.function_associations : {
          event_type = event_type
          code       = association.code
          runtime    = association.runtime
          publish    = association.publish
          comment    = association.description
        }
      ]
    ]) : "ordered-${idx}-${association.event_type}" => association
  })
  lambda_function_associations = merge({
    for key, association in var.default_behavior.lambda_function_associations : "default-${key}" => association
    }, {
    for idx, association in flatten([
      for behavior in var.behaviors : [
        for event_type, association in behavior.lambda_function_associations : {
          artifacts_dir  = association.artifacts_dir
          event_type     = event_type
          include_body   = association.include_body
          source_path    = association.source_path
          runtime        = association.runtime
          handler        = association.handler
          publish        = association.publish
          lambda_at_edge = association.lambda_at_edge
          description    = association.description
        }
      ]
    ]) : "ordered-${idx}-${association.event_type}" => association
  })
  # has_cf_origin_req_env_vars         = length(var.cf_origin_req_env_vars) > 0 ? true : false
}
