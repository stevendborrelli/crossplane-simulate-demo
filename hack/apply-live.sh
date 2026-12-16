#!/usr/bin/env bash
# Applies a checkout of this repository to the current cluster and waits for
# it to become ready. The simulate workflow applies the pull request's base
# branch this way, as the live state the pull request is simulated against.
set -euo pipefail

dir="${1:-.}"

kubectl apply -f "${dir}/platform/packages.yaml"
kubectl wait providers.pkg.crossplane.io,functions.pkg.crossplane.io --all \
  --for=condition=Healthy --timeout=5m

kubectl apply -f "${dir}/platform/namespaces.yaml" -f "${dir}/platform/xrd.yaml"
kubectl wait compositeresourcedefinitions.apiextensions.crossplane.io --all \
  --for=condition=Established --timeout=2m
kubectl apply -f "${dir}/platform/composition.yaml"

kubectl apply -f "${dir}/apps/" -f "${dir}/managed/"
kubectl wait apps.demo.example.org --all -A --for=condition=Ready --timeout=5m
kubectl wait nopresources.nop.crossplane.io --all -A --for=condition=Ready --timeout=5m

kubectl get apps.demo.example.org,nopresources.nop.crossplane.io -A
