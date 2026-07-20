# outputs.tf — terraform-google-network-services-mesh
#
# id then self_link first, per house convention. Both confirmed present on this resource (unlike
# several sibling network_security_*/network_services_* resources in this catalog that lack
# self_link entirely).

output "id" {
 description = "Terraform-internal id, format `projects/{{project}}/locations/{{location}}/meshes/{{name}}`. Consumed by terraform-google-network-services-http-route/grpc-route/tcp-route/tls-route's own `meshes` list argument."
 value = google_network_services_mesh.this.id
}

output "self_link" {
 description = "Server-defined full URL of this Mesh resource."
 value = google_network_services_mesh.this.self_link
}

output "name" {
 description = "The mesh's short name (echoes `var.name`)."
 value = google_network_services_mesh.this.name
}
