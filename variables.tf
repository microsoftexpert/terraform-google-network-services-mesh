# variables.tf — terraform-google-network-services-mesh
#
# Standalone module: single keystone `google_network_services_mesh.this`, no `for_each`-managed
# child collection. Verified against the live `hashicorp/google ~> 7.0` schema (v7.39.0),
# cross-checked against the provider's own Argument Reference / Attributes Reference
# documentation — both sources agree):
#
# name (Required) string — short name of the Mesh resource.
# labels (Optional) map(string), non-authoritative (see effective_labels/
# terraform_labels computed attributes — this module only
# manages the labels present in its own configuration).
# description (Optional) string, max length 1024 characters (enforced server-side).
# interception_port (Optional) number, 1-65535 — instructs the SIDECAR proxy to listen on the
# specified port of localhost (127.0.0.1). If unset, the API's own
# default of 15001 applies server-side; this module does NOT
# re-implement that default locally (no `default = 15001` here).
# Confirmed GA — appears in the plain (non-google-beta) resource
# doc's Argument Reference with no "(Beta)" annotation, and the
# doc's own first Example Usage sets it directly on the default
# provider.
# location (Optional) string — "Only the value 'global' is currently allowed;
# defaults to 'global' if omitted." Deliberately NOT restricted by
# a validation {} block (see the variable below for the
# full reasoning) — GCP has a documented history of adding
# regionality to previously-global resource families over time.
# project (Optional) — NOT modeled here per this suite's authentication-model convention
# (no module in this library invents a project/region/zone/
# credentials variable).
# deletion_policy (Optional) string, provider default "DELETE", enum DELETE|ABANDON|PREVENT.
# THIS MODULE DEFAULTS TO "PREVENT" — a documented secure-default
# extension (see the variable below).
# id (computed) projects/{{project}}/locations/{{location}}/meshes/{{name}}
# self_link (computed) Server-defined URL of this resource — CONFIRMED PRESENT (unlike some
# sibling network_security_* resources in this catalog that have
# no self_link at all).
# Timeouts: create/update/delete all default 30 minutes (confirmed).
#
# ------------------------------------------------------------------------------------------------
# NO NESTED CONFIGURATION BLOCKS — the flattest resource authored in this catalog to date.
#
# Every argument above is a plain scalar or the universal `labels` map. There is no nested
# single-object block (unlike, e.g., `ip_configuration` on a SQL instance) and no repeating block.
# `main.tf` therefore needs exactly one `dynamic` block in the whole file — `timeouts` — and every
# other argument is a direct `var.x` / `try(var.x, null)` reference.
# ------------------------------------------------------------------------------------------------
# NO `type` ARGUMENT — informational note, not a gap to "fix":
#
# The sibling HttpRoute resource's own doc text states "The attached Mesh should be of a type
# SIDECAR," implying the underlying API has a Mesh `type` concept. This Terraform resource's
# schema has NO `type` argument at all (confirmed absent from the Argument Reference). Every Mesh
# this module can create is therefore implicitly the only kind the API lets Terraform create today
# (the SIDECAR-compatible kind). Do not invent a `type` variable — there is nothing in the schema
# for it to set.
# ------------------------------------------------------------------------------------------------
# NO `project` VARIABLE — per this suite's authentication-model convention, `project` is never a module
# variable in this library. The caller's `google` provider configuration (or an explicit
# per-resource override supplied by the *composing* root module, which this module does not
# invent) supplies it.
# ------------------------------------------------------------------------------------------------

variable "name" {
 description = <<-EOT
 Short name of the Mesh resource (`google_network_services_mesh.this.name`). Required, no
 default — confirmed against the live schema.

 **Force-new and part of this resource's own identity**: `name` is the final path segment of
 the resource's `id` (`projects/{{project}}/locations/{{location}}/meshes/{{name}}`). There is
 no in-place rename; changing this value destroys and recreates the mesh, including any
 downstream route resource whose `meshes` list references this mesh's `id`.
 EOT
 type = string

 validation {
 condition = length(trimspace(var.name)) > 0
 error_message = "name: must be a non-empty string — this is the required Mesh resource name."
 }
}

variable "location" {
 description = <<-EOT
 Location of the Mesh resource (`google_network_services_mesh.this.location`). Optional;
 defaults to `"global"` to match the confirmed live doc text: "Only the value 'global' is
 currently allowed; defaults to 'global' if omitted."

 Deliberately NOT validated against a hardcoded `contains(["global"],...)` allow-list,
 consistent with this catalog's standing decision for `terraform-google-kms-keyring` /
 `terraform-google-certificate-authority` / `terraform-google-network-security-address-group` /
 `terraform-google-network-security-security-profile` — GCP has a documented history of adding
 regionality to previously-global resource families over time, and a hardcoded single-value
 validation would go stale the moment that happens. As of this session's confirmation,
 `"global"` is the only value the live API accepts; an unsupported value is rejected by the API
 at `apply`, not caught by this library's plan-only `validate`/`fmt` gate.

 **Force-new**: `location` is part of the resource's own `id`
 (`projects/{{project}}/locations/{{location}}/meshes/{{name}}`); changing it destroys and
 recreates the mesh.
 EOT
 type = string
 default = "global"
}

variable "description" {
 description = <<-EOT
 Free-text description of the mesh (`google_network_services_mesh.this.description`). Optional;
 defaults to `null`. Confirmed server-side ceiling of 1024 characters — not enforced by a local
 `validation {}` block (the exact ceiling is a documented API-side constraint the caller can
 trust from the live doc text itself, not something this module re-implements as a guessed
 character-count check). Not force-new.
 EOT
 type = string
 default = null
}

variable "interception_port" {
 description = <<-EOT
 TCP port (1-65535) the SIDECAR proxy listens on at localhost (127.0.0.1) for redirected
 traffic (`google_network_services_mesh.this.interception_port`). Applicable only for sidecar
 proxy deployments. Optional; defaults to `null` — **the API's own server-side default of
 `15001` applies when this is left unset; this module deliberately does not re-implement that
 default locally** (no `default = 15001` here — leaving the argument entirely unset at the API
 level is not the same as this module hardcoding the number it currently expects).

 Confirmed GA in this provider version — appears in the plain (non-`google-beta`) resource
 doc's Argument Reference with no "(Beta)" annotation, and the doc's own first Example Usage
 block ("Network Services Mesh Basic") sets it directly on the default provider. Not force-new.
 EOT
 type = number
 default = null

 validation {
 condition = var.interception_port == null || (var.interception_port >= 1 && var.interception_port <= 65535)
 error_message = "interception_port: when set, must be an integer between 1 and 65535."
 }
}

variable "deletion_policy" {
 description = <<-EOT
 Whether Terraform is prevented from destroying the mesh (`google_network_services_mesh.this.deletion_policy`).
 One of `"DELETE"`, `"ABANDON"`, or `"PREVENT"`. Confirmed present on
 `google_network_services_mesh` in the live schema, provider default `"DELETE"`.

 **`deletion_policy` secure-by-default extension** (this suite has no pre-existing Mesh-specific
 row — added by this module): defaults to `"PREVENT"` here, NOT the provider's own `"DELETE"`
 default, mirroring `terraform-google-kms-keyring` / `terraform-google-vertex-ai-index` /
 `terraform-google-network-security-security-profile`'s identical reasoning. This batch's own
 `terraform-google-network-services-http-route` and `terraform-google-network-services-grpc-route` both
 reference this module's `id` via their own `meshes` list argument, and this suite's proposed
 module catalog names two more not-yet-built siblings (tcp-route, tls-route) that would do the same —
 an accidental destroy here has an immediate, multi-module blast radius across every route
 resource that references this mesh. Set `"DELETE"` to accept the provider's native destroy
 semantics, or `"ABANDON"` to remove the mesh from Terraform state without calling the delete
 API.
 EOT
 type = string
 default = "PREVENT"

 validation {
 condition = contains(["DELETE", "ABANDON", "PREVENT"], var.deletion_policy)
 error_message = "deletion_policy: must be one of \"DELETE\", \"ABANDON\", or \"PREVENT\"."
 }
}

variable "labels" {
 description = <<-EOT
 Labels applied to the mesh. Confirmed present on `google_network_services_mesh` in the live
 schema — non-authoritative per the provider (this module only manages the labels present in
 its own configuration; see the `effective_labels`/`terraform_labels` computed attributes for
 the full merged view). GCP label keys/values must be lowercase; contain only lowercase
 letters, numbers, underscores, or hyphens; and be 63 characters or fewer each. Keys must start
 with a lowercase letter.
 EOT
 type = map(string)
 default = {}

 validation {
 condition = alltrue([
 for k, v in var.labels: can(regex("^[a-z][a-z0-9_-]{0,62}$", k)) && can(regex("^[a-z0-9_-]{0,63}$", v))
 ])
 error_message = "labels: keys must start with a lowercase letter and contain only lowercase letters, numbers, underscores, or hyphens (max 63 chars); values must match the same character set (max 63 chars)."
 }
}

variable "timeouts" {
 description = <<-EOT
 Optional create/update/delete timeouts for `google_network_services_mesh.this`. Confirmed
 against the live schema: this resource supports all three operations, each defaulting to 30
 minutes.
 EOT
 type = object({
 create = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
}
