variable "namespace" {
  type        = string
  default     = null
  description = <<-EOT
    Usually an abbreviation of your organization name, e.g. 'eg' or 'cp', to help ensure generated IDs are globally unique.
  EOT
}

variable "stage" {
  type        = string
  default     = null
  description = <<-EOT
    Usually used to indicate role, e.g. 'prod', 'staging', 'source', 'build', 'test', 'deploy', 'release'.
  EOT
}

variable "name" {
  type        = string
  default     = null
  description = <<-EOT
    Usually the component or solution name, e.g. 'app' or 'jenkins'.
  EOT
}
