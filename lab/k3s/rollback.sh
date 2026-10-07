#!/usr/bin/env bash
#
# lab/k3s/rollback.sh – ruller Fase 0 tilbage: fjerner det, bootstrap.sh satte op.
#
# Scriptet er bevidst "destruktivt med bremser":
#   - det viser, hvad der sker, og kræver bekræftelse
#   - --dry-run viser handlingerne uden at udføre dem
#   - --yes springer bekræftelsen over (til automatisering)
#
# Data der forsvinder ved fuld rollback: hele k3s-klyngen og alt i den
# (namespaces, volumes, Jenkins-hjem, repos, secrets).
#
# Bemærk: --keep-k3s bevarer klyngen, men sletter STADIG lab-namespaces og
# dermed også alt installeret i dem (Jenkins, Helm-releases, Gitea, Vault …).
# Vil du kun fjerne Jenkins, så brug lab/jenkins/rollback.sh i stedet.
#
# Brug:
#   ./lab/k3s/rollback.sh --dry-run          # se hvad der ville ske
#   ./lab/k3s/rollback.sh --keep-k3s         # fjern kun lab-namespaces og hosts
#   ./lab/k3s/rollback.sh                    # fuld rollback (spørger først)
#
set -euo pipefail

LAB_DOMAIN="lab.local"
NAMESPACES=(jenkins gitea registry vault monitoring)
WITH_HOSTS=1
KEEP_K3S=0
ASSUME_YES=0
DRY_RUN=0

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

for arg in "$@"; do
  case "$arg" in
    --yes|-y)     ASSUME_YES=1 ;;
    --dry-run)    DRY_RUN=1 ;;
    --keep-k3s)   KEEP_K3S=1 ;;
    --keep-hosts) WITH_HOSTS=0 ;;
    -h|--help)    sed -n '2,18p' "$0"; exit 0 ;;
    *)            die "Ukendt argument: $arg" ;;
  esac
done

log "Rollback af Fase 0 (k3s-laboratoriet)"
if [ "$DRY_RUN" = "1" ]; then
  warn "DRY-RUN: ingen ændringer bliver udført."
fi

# --- 0. Advarsler om hvad der forsvinder ---------------------------------
if need_cmd kubectl && kubectl get nodes >/dev/null 2>&1; then
  for ns in "${NAMESPACES[@]}"; do
    if need_cmd helm && helm list -n "$ns" -q 2>/dev/null | grep -q .; then
      warn "Namespace '$ns' indeholder Helm-releases, som også forsvinder: $(helm list -n "$ns" -q | paste -sd, -)"
    fi
  done
fi

if [ "$KEEP_K3S" -eq 0 ]; then
  warn "Fuld rollback fjerner hele k3s-klyngen inkl. alle volumes."
else
  warn "Beholder k3s, men sletter lab-namespaces og deres volumes."
fi

confirm "Fortsæt med rollback?" || { log "Afbrudt – intet er ændret."; exit 0; }

# --- 1. Namespaces --------------------------------------------------------
if [ "$KEEP_K3S" -eq 1 ]; then
  if need_cmd kubectl && kubectl get nodes >/dev/null 2>&1; then
    for ns in "${NAMESPACES[@]}"; do
      if kubectl get namespace "$ns" >/dev/null 2>&1; then
        log "Sletter namespace '$ns'."
        run kubectl delete namespace "$ns" --wait=false || warn "Kunne ikke slette '$ns'."
      fi
    done
  else
    warn "kubectl eller klyngen er ikke tilgængelig – springer namespaces over."
  fi
else
  log "Springer namespaces over: k3s-uninstall fjerner hele datastore."
fi

# --- 2. /etc/hosts --------------------------------------------------------
if [ "$WITH_HOSTS" -eq 1 ] && grep -q "$LAB_DOMAIN" /etc/hosts 2>/dev/null; then
  log "Fjerner $LAB_DOMAIN-linjer fra /etc/hosts (backup: /etc/hosts.bak)."
  run sudo sed -i.bak -e "/${LAB_DOMAIN}/d" -e "/# Jenkins-laboratorium/d" /etc/hosts
fi

# --- 3. kubeconfig --------------------------------------------------------
# Kun når k3s selv fjernes: beholdes klyngen, har vi stadig brug for kubeconfig.
if [ "$KEEP_K3S" -eq 1 ]; then
  ok "Beholder ~/.kube/config (k3s kører videre med --keep-k3s)."
elif [ -f "${HOME}/.kube/config" ]; then
  if [ -r /etc/rancher/k3s/k3s.yaml ] && cmp -s /etc/rancher/k3s/k3s.yaml "${HOME}/.kube/config"; then
    log "Flytter den k3s-genererede ~/.kube/config til config.bak-fase0."
    run mv "${HOME}/.kube/config" "${HOME}/.kube/config.bak-fase0"
  else
    ok "Beholder ~/.kube/config – den ser ikke ud til at være skrevet af bootstrap."
  fi
fi

# --- 4. k3s ---------------------------------------------------------------
if [ "$KEEP_K3S" -eq 0 ]; then
  if [ -x /usr/local/bin/k3s-uninstall.sh ]; then
    log "Kører k3s-uninstall.sh."
    run sudo /usr/local/bin/k3s-uninstall.sh
  else
    warn "Fandt ikke /usr/local/bin/k3s-uninstall.sh – er k3s installeret?"
  fi
else
  ok "Beholder k3s (--keep-k3s)."
fi

# --- 5. Rester ------------------------------------------------------------
log "helm-binæren i ~/.local/bin røres ikke. Fjern den selv med: rm -f ~/.local/bin/helm"
ok "Rollback af Fase 0 afsluttet."
