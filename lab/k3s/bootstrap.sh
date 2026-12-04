#!/usr/bin/env bash
#
# Idempotent opsaetning af et enkelt-node k3s-laboratorium til Jenkins.
#
# Installerer (hvis de mangler):
#   - k3s            (server, kubeconfig world-readable)
#   - helm           (i ~/.local/bin; mappen skal vaere paa PATH)
# og opretter bagefter de namespaces, laboratoriet bruger.
#
# Kraever netadgang, curl, kubectl og sudo til k3s-installationen.
# kubectl installeres ikke af dette script.
#
# Brug:
#   ./lab/k3s/bootstrap.sh              # k3s + helm + namespaces
#   ./lab/k3s/bootstrap.sh --with-hosts # ... og poster *.lab.local i /etc/hosts
#
set -euo pipefail

LAB_DOMAIN="lab.local"
NAMESPACES=(jenkins gitea registry vault monitoring)
WITH_HOSTS=0

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib/common.sh
. "${SCRIPT_DIR}/../lib/common.sh"

for arg in "$@"; do
  case "$arg" in
    --with-hosts) WITH_HOSTS=1 ;;
    -h|--help)    sed -n '2,20p' "$0"; exit 0 ;;
    *)            die "Ukendt argument: $arg" ;;
  esac
done

# --- 0. Forudsætninger ---------------------------------------------------
need_cmd curl || die "curl mangler – se README.md under 'Forudsætninger og ny maskine'."
need_cmd kubectl || die "kubectl mangler – installér den først, se README.md under 'Forudsætninger og ny maskine'."
if [ "${EUID}" -ne 0 ]; then
  need_cmd sudo || die "sudo mangler, og scriptet kører ikke som root."
fi

# --- 1. Ressource-check ---------------------------------------------------
if need_cmd free; then
  avail_mb="$(free -m | awk '/^Mem:/ {print $7}')"
  if [ "${avail_mb:-0}" -lt 1500 ]; then
    warn "Kun ${avail_mb} MB ledig RAM. Luk tunge programmer foer du fortsaetter."
  fi
fi

# --- 2. k3s ---------------------------------------------------------------
if need_cmd k3s || [ -x /usr/local/bin/k3s ]; then
  log "k3s er allerede installeret – springer over."
else
  log "Installerer k3s (server, kubeconfig-mode 644)."
  curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --write-kubeconfig-mode 644" sh -
fi

# --- 3. kubeconfig for den aktuelle bruger --------------------------------
if [ -r /etc/rancher/k3s/k3s.yaml ]; then
  mkdir -p "${HOME}/.kube"
  if [ ! -f "${HOME}/.kube/config" ] || ! cmp -s /etc/rancher/k3s/k3s.yaml "${HOME}/.kube/config"; then
    log "Opdaterer ~/.kube/config ud fra k3s."
    cp /etc/rancher/k3s/k3s.yaml "${HOME}/.kube/config"
    chmod 600 "${HOME}/.kube/config"
  else
    log "Kubeconfig er allerede i sync."
  fi
else
  die "Kan ikke laese /etc/rancher/k3s/k3s.yaml – kubeconfig kunne ikke oprettes."
fi

# --- 4. helm --------------------------------------------------------------
if need_cmd helm; then
  log "helm er allerede installeret – springer over."
else
  log "Installerer helm i \${HOME}/.local/bin."
  export HELM_INSTALL_DIR="${HOME}/.local/bin"
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
fi
if ! need_cmd helm; then
  warn "helm er installeret i \${HOME}/.local/bin, men mappen er ikke i PATH."
  warn "Tilfoej: export PATH=\"\${HOME}/.local/bin:\${PATH}\""
fi

# --- 5. Vent paa at noden er klar, og opret namespaces --------------------
log "Venter paa at noden bliver Ready."
node_ready=0
for _ in $(seq 1 30); do
  if kubectl get nodes 2>/dev/null | grep -q ' Ready '; then node_ready=1; break; fi
  sleep 2
done
if [ "$node_ready" -ne 1 ]; then
  die "k3s-API'et svarede ikke inden for 60 sekunder. Kører k3s? Tjek: sudo systemctl status k3s"
fi
kubectl get nodes

for ns in "${NAMESPACES[@]}"; do
  kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
done
log "Namespaces klar: ${NAMESPACES[*]}"

# --- 6. Valgfrit: /etc/hosts ---------------------------------------------
if [ "$WITH_HOSTS" -eq 1 ]; then
  if grep -q "jenkins.${LAB_DOMAIN}" /etc/hosts 2>/dev/null; then
    log "/etc/hosts har allerede ${LAB_DOMAIN}-poster."
  else
    log "Tilfoejer *.${LAB_DOMAIN} til /etc/hosts (kræver sudo)."
    sudo tee -a /etc/hosts >/dev/null <<EOF

# Jenkins-laboratorium
127.0.0.1 jenkins.${LAB_DOMAIN} gitea.${LAB_DOMAIN} vault.${LAB_DOMAIN} sonarqube.${LAB_DOMAIN}
EOF
  fi
elif ! grep -q "${LAB_DOMAIN}" /etc/hosts 2>/dev/null; then
  warn "/etc/hosts mangler *.${LAB_DOMAIN}-poster – ingress-navnene vil ikke virke."
  warn "Kør scriptet igen med --with-hosts for at tilføje dem."
fi

cat <<'EOF'

Færdig. Klyngen og de fem namespaces er klar – de er tomme, indtil Fase 1
installerer Jenkins. "No resources found" i jenkins-namespacet er derfor
forventet lige nu; dette script installerer ikke Jenkins.

Næste skridt (Fase 1 i PLAN.md):
  1. helm repo add jenkins https://charts.jenkins.io --force-update
  2. Opret admin-secret:
       kubectl create secret generic jenkins-admin -n jenkins \
         --from-literal=jenkins-admin-user=admin \
         --from-literal=jenkins-admin-password="$(openssl rand -base64 18)"
  3. helm upgrade --install jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
       -f jenkins/helm-values.yaml \
       --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'
  4. kubectl get pods -n jenkins        # engangssvar

Tip: kør trin 4 uden -w. Med -w venter kubectl for evigt på ændringer.
EOF
