# ev-trial

Terraform infrastructure for **ev-trial** on GCP.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install)
- [gcloud CLI](https://cloud.google.com/sdk/docs/install) (authenticated via `gcloud auth login`)
- GNU Make

## Usage

### 1. Set environment

```bash
source env.sh dev    # or prod
```

### 2. Run terraform (from `tf-workloads/`)

```bash
cd tf-workloads

make prep            # init backend + select/create workspace
make plan            # plan changes
make apply           # apply changes
make destroy         # tear down resources
make fmt             # check formatting
make validate        # validate config
```

### 3. Switch environment

```bash
source env.sh prod   # re-source with different env
```
