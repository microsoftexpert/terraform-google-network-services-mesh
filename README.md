# ☁️ Google Cloud Service Mesh **Mesh** Terraform Module

> Provisions a Cloud Service Mesh (Traffic Director) Mesh — a named, logical routing-domain
> grouping for SIDECAR-proxy workload-to-workload communication — targeting `hashicorp/google ~> 7.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC)
![Provider](https://img.shields.io/badge/google-~%3E7.0-4285F4)
![Module](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-174EA6)

---

## 🧩 Overview

- Creates exactly one `google_network_services_mesh` resource — the named routing-domain grouping
 that Cloud Service Mesh / Traffic Director route resources attach to.
- Creates the grouping **only**. Actual traffic routing behavior (path/method matching, traffic
 splitting, retries, timeouts) is entirely defined by separate route resources
 (`google_network_services_http_route`/`grpc_route`/`tcp_route`/`tls_route`) that reference this
 module's `id` — none of which this module creates or manages.
- No nested configuration blocks at all — the flattest resource in this catalog to date.

> 💡 **Why it matters:** a Mesh is the addressing/attachment point every Service Mesh route
> resource needs before it can exist. Get this module's `id` wired correctly into a route's
> `meshes` list, and every subsequent routing decision (traffic splitting, retries, mTLS via
> `terraform-google-network-services-endpoint-policy`) builds on top of it.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 THIS["terraform-google-network-services-mesh<br/>(this module)"]:::thismodule
 HTTP["terraform-google-network-services-http-route<br/>(same batch)"]:::keystone
 GRPC["terraform-google-network-services-grpc-route<br/>(same batch)"]:::keystone
 TCP["terraform-google-network-services-tcp-route<br/>(catalog-proposed, not yet built)"]:::gap
 TLS["terraform-google-network-services-tls-route<br/>(catalog-proposed, not yet built)"]:::gap
 GW["google_network_services_gateway<br/>(confirmed GA, no module yet)"]:::gap

 THIS -->|"meshes = [id]"| HTTP
 THIS -->|"meshes = [id]"| GRPC
 THIS -.->|"meshes = [id] (future)"| TCP
 THIS -.->|"meshes = [id] (future)"| TLS
 THIS -.->|"could also attach via gateways (no module yet)"| GW

 classDef thismodule fill:#4285F4,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
 classDef keystone fill:#174EA6,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
 classDef gap fill:#E8EAED,color:#202124,stroke:#EA4335,stroke-width:1px,stroke-dasharray: 3 3;
```

Validated via the Mermaid Chart MCP (`valid: true`).

This module is the catalog's first slice into the `network_services_*` (Cloud Service Mesh)
domain. `terraform-google-network-services-http-route` and `terraform-google-network-services-grpc-route`
(both authored in this same batch) are real, confirmed consumers of this module's `id` via their
own `meshes` list argument — note the edge label consumes **`id`, not `self_link`**.
`terraform-google-network-services-tcp-route`/`tls-route` are named in this suite's proposed module
catalog as future siblings following the identical pattern. `google_network_services_gateway` is a
**confirmed-to-exist GA resource** (provider_doc_id `12684006`, "Gateway represents the
configuration for a proxy, typically a load balancer") that is genuinely absent from this
catalog — a real backlog gap, not a resource confirmed absent from the GA provider entirely (the
way `google_api_gateway_*`/`google_dataflow_flex_template_job` were in earlier tiers).

---

## 🧬 What this builds

```mermaid
flowchart TB
 subgraph Inputs
 NAME["var.name"]
 LOC["var.location"]
 DESC["var.description"]
 PORT["var.interception_port"]
 DP["var.deletion_policy"]
 LBL["var.labels"]
 TO["var.timeouts"]
 end

 KEYSTONE["google_network_services_mesh.this<br/>(no nested blocks except timeouts)"]:::keystone

 subgraph Outputs
 ID["id"]
 SL["self_link"]
 NM["name"]
 end

 NAME --> KEYSTONE
 LOC --> KEYSTONE
 DESC --> KEYSTONE
 PORT --> KEYSTONE
 DP --> KEYSTONE
 LBL --> KEYSTONE
 TO --> KEYSTONE

 KEYSTONE --> ID
 KEYSTONE --> SL
 KEYSTONE --> NM

 classDef keystone fill:#174EA6,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
```

Validated via the Mermaid Chart MCP (`valid: true`). Unlike almost every other standalone module
in this catalog, there are no nested child blocks to show — every input maps directly onto a
scalar argument on the single keystone resource.

**Resource inventory:** `google_network_services_mesh.this` (1 resource, no `for_each` children).

---

## ✅ Provider / Versions

| Component | Requirement |
|---|---|
| Terraform | `>= 1.12.0` |
| `hashicorp/google` | `~> 7.0` (resolved v7.39.0 during authoring) |
| Provider block | None — the caller configures `google` |

**Schema notes that bite:**
- `interception_port` is **confirmed GA**, not Beta — no `(Beta)` annotation in the live Argument
 Reference, and the doc's own first Example Usage sets it on the default (non-`google-beta`)
 provider.
- **Total absence of nested blocks.** This is the flattest resource authored in this catalog to
 date — every argument is a scalar or the universal `labels` map.
- **The id-vs-self_link consumption asymmetry is the single most consequential finding for anyone
 wiring this module into a route module.** `meshes` list arguments on HttpRoute/GrpcRoute (and
 the proposed TcpRoute/TlsRoute) consume this module's `id`, never `self_link`.
- `location` is `"global"`-only as of this session's confirmation, with no hardcoded
 `validation{}` (GCP has a documented history of adding regionality to previously-global resource
 families over time).
- The Mesh `type`/SIDECAR concept referenced in the sibling HttpRoute resource's own doc text is
 **informational only** — this resource's schema has no `type` argument at all.

---

## 🔑 Required IAM Roles

- `roles/networkservices.admin` — confirmed correct via a direct fetch of Google's own IAM
 roles-permissions reference this session. This corrects an earlier candidate role name,
 `roles/networkservices.networkServicesAdmin`, which does not exist under that ID.

---

## ☁️ GCP Prerequisites

- `networkservices.googleapis.com` enabled on the target project (via
 `terraform-google-project-services`) — confirmed correct, matching this resource's own "Network
 Services" subcategory.

---

## 📁 Module Structure

```
terraform-google-network-services-mesh/
├── providers.tf # required_providers + required_version — NO provider {} block
├── variables.tf # name, location, description, interception_port, deletion_policy, labels, timeouts
├── main.tf # google_network_services_mesh.this — no nested blocks except timeouts
├── outputs.tf # id, self_link, name
├── README.md
├── SCOPE.md
└── examples/
 └── basic/
```

---

## ⚙️ Quick Start

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name = "casey-prod-mesh"
}
```

The caller's root module configures the `google` provider (project, region/zone, and
authentication via ADC, Workload Identity Federation, or a service account key supplied
out-of-band) — this module accepts none of those as variables.

---

## 🔌 Cross-Module Contract

**Consumes:** none required — this is a foundational module for the `network_services_*` family.

**Emits:**

| Output | Description | Consumed by |
|---|---|---|
| `id` | `projects/{{project}}/locations/{{location}}/meshes/{{name}}` — **consumed via `meshes` list on route modules, not `self_link`** | `terraform-google-network-services-http-route`, `terraform-google-network-services-grpc-route` |
| `self_link` | Full GCP API URL | Operational/troubleshooting reference only |
| `name` | Echoes `var.name` | Operational reference |

---

## 📚 Example Library

<details><summary><strong>1 · Minimal mesh, name only</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name = "casey-prod-mesh"
}
```

</details>

<details><summary><strong>2 · Custom interception_port</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name              = "casey-custom-port-mesh"
  interception_port = 15002
}
```

</details>

<details><summary><strong>3 · Relying on the API's own interception_port default</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name = "casey-default-port-mesh"
  # interception_port intentionally omitted
}
```

> ℹ️ Leaving `interception_port` unset does not mean "no interception port" — the API applies its
> own server-side default of `15001`. This module deliberately does not re-implement that default
> locally.

</details>

<details><summary><strong>4 · Description and labels</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name        = "casey-prod-mesh"
  description = "Production Cloud Service Mesh for the payments platform"

  labels = {
    environment = "prod"
    team        = "platform"
  }
}
```

</details>

<details><summary><strong>5 · Custom timeouts for a slow environment</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name = "casey-slow-env-mesh"

  timeouts = {
    create = "45m"
    update = "45m"
    delete = "45m"
  }
}
```

</details>

<details><summary><strong>6 · deletion_policy = "PREVENT" (the default)</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name            = "casey-prod-mesh"
  deletion_policy = "PREVENT"
}
```

> ℹ️ This is the module's default even if omitted. Every route resource that references this
> mesh's `id` has an immediate, multi-module blast radius if this mesh is accidentally destroyed —
> `PREVENT` guards against that.

</details>

<details><summary><strong>7 · deletion_policy = "DELETE" (explicit opt-out)</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name            = "casey-scratch-mesh"
  deletion_policy = "DELETE"
}
```

> ⚠️ Only use this for a genuinely scratch/throwaway mesh with no route resources depending on it.

</details>

<details><summary><strong>8 · deletion_policy = "ABANDON"</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name            = "casey-abandoned-mesh"
  deletion_policy = "ABANDON"
}
```

> 🔒 Removes the mesh from Terraform state without calling the delete API — the mesh continues to
> exist in GCP, unmanaged.

</details>

<details><summary><strong>9 · Interception port at the valid range boundary</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name              = "casey-boundary-port-mesh"
  interception_port = 65535
}
```

</details>

<details><summary><strong>10 · Multiple meshes via for_each in the caller's own composition</strong></summary>

```hcl
locals {
  meshes = {
    "payments" = { name = "casey-payments-mesh" }
    "orders"   = { name = "casey-orders-mesh" }
  }
}

module "mesh" {
  for_each = local.meshes
  source   = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name = each.value.name
}
```

</details>

<details><summary><strong>11 · Explicit "global" location</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name     = "casey-explicit-global-mesh"
  location = "global"
}
```

</details>

<details><summary><strong>12 · Consuming the id output directly</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name = "casey-prod-mesh"
}

output "mesh_id_for_routes" {
  value = module.mesh.id # NOT module.mesh.self_link
}
```

</details>

<details><summary><strong>13 · 🏗️ End-to-end composition</strong></summary>

```hcl
module "mesh" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-mesh.git?ref=v1.0.0"

  name = "casey-prod-mesh"
}

module "backend_service" {
  source = "git::https://github.com/microsoftexpert/terraform-google-backend-service.git?ref=v1.0.0"

  name = "casey-prod-backend"
  #... health_check_self_link, backends, etc.
}

module "http_route" {
  source = "git::https://github.com/microsoftexpert/terraform-google-network-services-http-route.git?ref=v1.0.0"

  name      = "casey-prod-http-route"
  hostnames = ["payments.internal"]

  # Consumes the mesh's `id`, NOT `self_link` — this is the single most consequential wiring
  # decision in this whole composition.
  meshes = [module.mesh.id]

  rules = {
    "default" = {
      action = {
        destinations = [
          { service_name = module.backend_service.self_link, weight = 100 }
        ]
      }
    }
  }
}
```

</details>

---

## 📥 Inputs

| Variable | Type | Default | Notes |
|---|---|---|---|
| `name` | `string` | — (required) | Force-new; part of the resource's own `id` |
| `location` | `string` | `"global"` | Only value currently accepted; no hardcoded validation |
| `description` | `string` | `null` | Not force-new; 1024-char server-side ceiling |
| `interception_port` | `number` | `null` | 1-65535; API defaults to 15001 server-side if unset |
| `deletion_policy` | `string` | `"PREVENT"` | Closed enum: `DELETE`, `ABANDON`, `PREVENT` |
| `labels` | `map(string)` | `{}` | GCP label format validated |
| `timeouts` | `object({...})` | `null` | create/update/delete, all default 30 minutes |

---

## 🧾 Outputs

| Output | Description |
|---|---|
| `id` | **The value downstream route modules actually consume** — flag this prominently |
| `self_link` | Full GCP API URL — NOT what `meshes` list arguments expect |
| `name` | Echoes `var.name` |

---

## 🧠 Architecture Notes

- **The id-vs-self_link consumption asymmetry is the single most important note in this whole
 module.** Every route resource's `meshes` list argument consumes this module's `id`, never
 `self_link`.
- **`interception_port` is confirmed GA** in this provider version — safe to rely on without a
 `google-beta` provider alias.
- **Zero nested configuration blocks.** The entire resource is scalars plus `labels` and
 `timeouts`.
- **The Mesh `type`/SIDECAR concept is informational only** — no corresponding Terraform argument
 exists.
- **`location` is `"global"`-only for now** — no hardcoded validation, since GCP has previously
 added regionality to formerly-global resource families.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (explicit) |
|---|---|---|
| Accidental multi-module destroy | `deletion_policy = "PREVENT"` | Caller sets `"DELETE"` or `"ABANDON"` explicitly |

This resource has no network-facing/public-exposure surface of its own to secure — it is a pure
logical routing-domain grouping. The actual traffic-exposure decisions live on the route/gateway
resources that reference it.

---

## 🚀 Runbook

```powershell
cd terraform-google-network-services-mesh
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin `?ref=v1.0.0` in consuming compositions, never a branch. A human applies from CI against a
specific environment's state.

---

## 🧪 Testing

`validate`/`fmt` confirm this module's flat argument shape is internally well-formed. They **cannot**
confirm that a referencing route's `meshes` entry actually resolves to a real, applied Mesh at
`apply` time, nor whether `networkservices.googleapis.com`/the `roles/networkservices.admin` IAM
role are ultimately correct for a given organization's policy — only a real `plan`/`apply` against
a live project, and independent verification of the IAM role against your org's actual role
catalog, would confirm those.

---

## 💬 Example Output

```
$ terraform output
id = "projects/casey-prod/locations/global/meshes/casey-prod-mesh"
self_link = "https://networkservices.googleapis.com/v1/projects/casey-prod/locations/global/meshes/casey-prod-mesh"
name = "casey-prod-mesh"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| A route's `meshes` entry silently fails to attach at apply time | The `meshes` list entry used this module's `self_link` instead of `id`, or was hand-typed and does not exactly match `projects/{{project}}/locations/global/meshes/{{name}}` | Reference this module's `id` output directly rather than `self_link` or a hand-built string |
| Destroying this mesh fails or is blocked | `deletion_policy = "PREVENT"` (the default) | Set `deletion_policy = "DELETE"` explicitly first, then destroy — after confirming no route resources still reference this mesh |
| A route created against this mesh has no visible effect on traffic | The referencing route/gateway isn't actually attached to a running Traffic Director-managed proxy | Verify the proxy configuration and Traffic Director setup outside Terraform — this module only manages the Mesh resource, not proxy attachment |

---

## 🔗 Related Docs

- [`google_network_services_mesh` provider docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_services_mesh)
- `terraform-google-network-services-http-route`, `terraform-google-network-services-grpc-route` (sibling
 consumers)
- This module's `SCOPE.md`
