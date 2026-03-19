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

# Activate
gcloud config set project "${PROJECT_ID}"
printf "\n  env:       %s\n  project:   %s\n  workspace: %s\n  bucket:    %s\n\n" \
  "${ENV}" "${PROJECT_ID}" "${TF_WORKSPACENAME}" "${TF_STATEBUCKET}"

unset _env
