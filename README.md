# ev-trial

Keycloak (HA) on GKE with CloudSQL PostgreSQL backend, served at
`https://keycloak.trial.envdevel.com/` — fully automated via Terraform + Helm.

## Architecture

```
Internet
  │
  ▼
Cloud DNS (keycloak.trial.envdevel.com)
  │
  ▼
GKE Ingress + Google-managed TLS
  │
  ▼
Keycloak (3 replicas, Helm) ──private──▶ CloudSQL PostgreSQL
  │                                        (private IP only)
  └── CloudSQL Auth Proxy (sidecar, Workload Identity)
```

## Prerequisites

| Tool | Purpose |
|------|---------|
| [Terraform](https://developer.hashicorp.com/terraform/install) | Infrastructure provisioning |
| [gcloud CLI](https://cloud.google.com/sdk/docs/install) | GCP authentication (`gcloud auth login`) |
| [pre-commit](https://pre-commit.com/#install) | Git hook framework |
| [terraform-docs](https://terraform-docs.io/user-guide/installation/) | Auto-generate Terraform docs |
| GNU Make | Task runner |

## Getting Started

### 1. Install pre-commit hooks

```bash
pre-commit install
```

### 2. Set environment

```bash
cd tf-workloads
source env.sh dev    # or prod
```

### 3. Run Terraform

```bash
make prep            # init backend + select/create workspace
make plan            # plan changes
make apply           # apply changes
make destroy         # tear down resources
make fmt             # check formatting
make validate        # validate config
```

### 4. Switch environment

```bash
source env.sh prod   # re-source with different env
```

## Repository Structure

```
config/              # Per-environment tfvars (dev, prod)
tf-workloads/        # Terraform root module
  helm/              # Helm value templates
```
