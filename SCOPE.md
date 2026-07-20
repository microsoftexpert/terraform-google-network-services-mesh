# SCOPE.md — terraform-google-network-services-mesh

## Design intent

A Cloud Service Mesh (Traffic Director) Mesh — a named, logical routing-domain grouping for
SIDECAR-proxy workload-to-workload communication. This module has **no nested configuration
blocks at all** — the flattest resource in this catalog to date — and **no natural `for_each`
child collection of its own**. Routing rules (HTTP/gRPC/TCP/TLS) are entirely separate top-level
resources that reference this module's `id` via their own `meshes` list argument; they are not
nested blocks under this resource and are not created or managed by this module.

## In scope

- `google_network_services_mesh.this` (single keystone, standalone — no child collection)

## 🔑 Required IAM Roles

- `roles/networkservices.admin` — confirmed correct via a direct fetch of Google's own IAM
  roles-permissions reference this session. This corrects an earlier candidate role name,
  `roles/networkservices.networkServicesAdmin`, which does not exist under that ID.

## ☁️ GCP Prerequisites

- `networkservices.googleapis.com` enabled on the target project — confirmed correct, matching
  this resource's own "Network Services" subcategory.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | `projects/{{project}}/locations/{{location}}/meshes/{{name}}` — **the value downstream route modules actually consume** via their own `meshes` list argument, never `self_link` | `terraform-google-network-services-http-route`, `terraform-google-network-services-grpc-route` (both this same batch), and the not-yet-built `tcp-route`/`tls-route` siblings named in this suite's module catalog |
| `self_link` | Server-defined full URL | Operational/troubleshooting reference only — NOT what `meshes` list arguments expect |
| `name` | Echoes `var.name` | Operational reference |

## Provider gotchas

- **`interception_port` is confirmed GA**, not Beta — appears in the plain (non-`google-beta`)
  resource doc's Argument Reference with no `(Beta)` annotation, and the doc's own first Example
  Usage block sets it directly on the default provider.
- **This resource has zero nested configuration blocks** — every argument is a plain scalar or the
  universal `labels` map. `main.tf` needs exactly one `dynamic` block (`timeouts`).
- **The Mesh `type`/SIDECAR concept is informational only.** The sibling HttpRoute resource's own
  doc text states "The attached Mesh should be of a type SIDECAR," implying an underlying API
  concept — but this Terraform resource's schema has **no `type` argument at all**. Every Mesh this
  module can create is implicitly the only kind the API lets Terraform create today.
- **`location` is `"global"`-only for now**, with no hardcoded `validation{}` — deliberately, since
  GCP has a documented history of adding regionality to previously-global resource families over
  time, and a hardcoded single-value check would go stale the moment that happens.
- **The id-vs-self_link consumption asymmetry is the single most consequential finding for anyone
  wiring this module into a route module.** `meshes` list arguments on HttpRoute/GrpcRoute (and the
  not-yet-built TcpRoute/TlsRoute) consume this module's `id`, not `self_link`. Passing `self_link`
  instead is schema-valid (both are strings) but produces a route that silently fails to attach at
  apply time.
- **`deletion_policy` defaults to `"PREVENT"`** — a documented secure-default extension
  (no pre-existing Mesh-specific row). This batch's own `http-route`/`grpc-route` modules (and the
  catalog's proposed `tcp-route`/`tls-route` siblings) all reference this module's `id` — an
  accidental destroy here has an immediate, multi-module blast radius across every route resource
  that references this mesh.

## Design decisions

- Kept **standalone**, not composite — despite being the conceptual "keystone" of the
  `network_services_*` Cloud Service Mesh family, this resource has no natural `for_each` child
  collection of its own. The route resources that reference it are independent top-level resources
  in separate module repos, consistent with this suite's standalone-module test.
- `deletion_policy` defaults to `"PREVENT"`, not the provider's native `"DELETE"` default, given the
  documented multi-module blast radius above.
