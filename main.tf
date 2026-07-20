# main.tf — terraform-google-network-services-mesh
#
# Standalone module: single keystone resource `this`, no natural
# for_each-managed child collection. This module manages ONLY the Mesh resource itself — a named,
# logical routing-domain grouping for SIDECAR-proxy workload-to-workload communication. It never
# creates the HttpRoute/GrpcRoute/TcpRoute/TlsRoute resources that reference this mesh's `id` via
# their own `meshes` list argument — see SCOPE.md / README.
#
# NO nested configuration blocks are rendered except `timeouts` — this resource's schema has none
# (the flattest resource in this catalog to date; see variables.tf's file-level comment). Does NOT
# emit a `type` argument (no such argument exists in the schema — the API-level SIDECAR concept is
# informational only, see variables.tf). Does NOT emit a `project` argument (house rule — no
# module in this library invents a project/region/zone/credentials variable).

resource "google_network_services_mesh" "this" {
 name = var.name
 location = var.location

 description = try(var.description, null)
 interception_port = try(var.interception_port, null)
 deletion_policy = var.deletion_policy
 labels = var.labels

 dynamic "timeouts" {
 for_each = var.timeouts != null ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}
