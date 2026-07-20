# Basic example — matches the README Quick Start.
#
# The caller's root module is responsible for configuring the `google` provider (ADC, WIF, or a
# service-account key per our authentication model); this example intentionally omits a
# `provider "google" {}` block for the same reason the module itself omits one.

terraform {
 required_version = ">= 1.12.0"

 required_providers {
 google = {
 source = "hashicorp/google"
 version = "~> 7.0"
 }
 }
}

module "mesh" {
 source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

 name = "casey-prod-mesh"
}

output "mesh_id" {
 value = module.mesh.id
}
