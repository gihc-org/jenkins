#!/usr/bin/env bash
#
# lab/jenkins/rollback.sh – ruller Fase 1 tilbage (Jenkins-deploymentet).
#
# Fjerner Helm-releasen 'jenkins' i namespace 'jenkins'. Som udgangspunkt
# bevares PVC'en (Jenkins-hjem med jobs, builds og historik), så en ny
# installation kan genoptage. Brug --delete-data for at slette det også.
#
# Brug:
#   ./lab/jenkins/rollback.sh --dry-run
#   ./lab/jenkins/rollback.sh                 # fjern release, behold data
#   ./lab/jenkins/rollback.sh --delete-data   # fjern også PVC
#   ./lab/jenkins/rollback.sh --delete-namespace
#
set -euo pipefail

RELEASE="jenkins"
NAMESPACE="jenkins"
ASSUME_YES=0
DRY_RUN=0
DELETE_DATA=0
DELETE_NAMESPACE=0

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

for arg in "$@"; do
  case "$arg" in
    --yes|-y)           ASSUME_YES=1 ;;
    --dry-run)          DRY_RUN=1 ;;
    --delete-data)      DELETE_DATA=1 ;;
    --delete-namespace) DELETE_NAMESPACE=1 ;;
    -h|--help)          sed -n '2,16p' "$0"; exit 0 ;;
    *)                  die "Ukendt argument: $arg" ;;
  esac
done

need_cmd helm || die "helm er ikke installeret."

if [ "$DRY_RUN" = "1" ]; then
  warn "DRY-RUN: ingen ændringer bliver udført."
fi

releases="$(helm list -n "$NAMESPACE" -q 2>/dev/null || true)"
if [ -z "$releases" ] && [ "$DELETE_NAMESPACE" -eq 0 ]; then
  ok "Ingen Helm-releases i '$NAMESPACE' – der er intet at rulle tilbage."
  exit 0
fi

if [ -n "$releases" ]; then
  log "Fandt releases i '$NAMESPACE': $(printf '%s' "$releases" | paste -sd, -)"
fi
if [ "$DELETE_DATA" -eq 1 ]; then
  warn "--delete-data sletter PVC'en og dermed Jenkins-hjem (jobs, builds, historik)."
fi

confirm "Rul Fase 1 tilbage i namespace '$NAMESPACE'?" || { log "Afbrudt – intet er ændret."; exit 0; }

if [ -n "$releases" ]; then
  log "Afinstallerer release '$RELEASE'."
  run helm uninstall "$RELEASE" -n "$NAMESPACE"
fi

if [ "$DELETE_DATA" -eq 1 ]; then
  log "Sletter PVC'er for releasen."
  run kubectl delete pvc -n "$NAMESPACE" -l "app.kubernetes.io/instance=$RELEASE" --ignore-not-found
fi

if [ "$DELETE_NAMESPACE" -eq 1 ]; then
  warn "Sletter hele namespace '$NAMESPACE' (inkl. secrets som jenkins-admin)."
  run kubectl delete namespace "$NAMESPACE" --wait=false
fi

ok "Rollback af Fase 1 afsluttet."
