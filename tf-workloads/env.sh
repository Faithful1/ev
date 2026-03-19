#!/usr/bin/env bash
# Usage: source env.sh <dev|prod>

_env="${1}"

if [[ -z "${_env}" || ! "${_env}" =~ ^(dev|prod)$ ]]; then
  echo "Usage: source env.sh <dev|prod>"
  return 1 2>/dev/null || exit 1
fi

# shared settings
PROJECT_ID="trial-study-5c462522"
TF_STATEBUCKET="ev-terraform-state-private"

# env-specific settings
ENV="${_env}"
SERVICE_NAME="ev-trial-${ENV}"
TF_WORKSPACENAME="${SERVICE_NAME}"

export ENV PROJECT_ID TF_STATEBUCKET SERVICE_NAME TF_WORKSPACENAME

# GKE settings
REGION="europe-west3"
GKE_CLUSTER="ev-gke-${ENV}"

export ENV PROJECT_ID TF_STATEBUCKET SERVICE_NAME TF_WORKSPACENAME REGION GKE_CLUSTER

# Activate
gcloud config set project "${PROJECT_ID}"

# Configure kubeconfig for GKE (token-based, no auth plugin needed)
_endpoint=$(gcloud container clusters describe "${GKE_CLUSTER}" \
  --region="${REGION}" --project="${PROJECT_ID}" \
  --format="value(endpoint)" 2>/dev/null)

if [[ -n "${_endpoint}" ]]; then
  _token=$(gcloud auth print-access-token 2>/dev/null)
  kubectl config set-cluster "${GKE_CLUSTER}" --server="https://${_endpoint}" --insecure-skip-tls-verify=true > /dev/null 2>&1
  kubectl config set-credentials "${GKE_CLUSTER}" --token="${_token}" > /dev/null 2>&1
  kubectl config set-context "${GKE_CLUSTER}" --cluster="${GKE_CLUSTER}" --user="${GKE_CLUSTER}" --namespace="ev-keycloak-${ENV}" > /dev/null 2>&1
  kubectl config use-context "${GKE_CLUSTER}" > /dev/null 2>&1
  echo "  kubeconfig: ${GKE_CLUSTER} (token expires ~1h)"
else
  echo "  kubeconfig: skipped (cluster not found)"
fi
unset _endpoint _token

printf "\n  env:       %s\n  project:   %s\n  workspace: %s\n  bucket:    %s\n\n" \
  "${ENV}" "${PROJECT_ID}" "${TF_WORKSPACENAME}" "${TF_STATEBUCKET}"
