# Filer, stier og kommandoer

**Verificeret:** 2026-12-08 på erstatningsmaskinen.

## Repository

| Sti | Indhold |
| --- | --- |
| `lab/k3s/bootstrap.sh` | Bootstrap af k3s, Helm, namespaces og hosts |
| `lab/k3s/rollback.sh` | Kontrolleret rollback af Fase 0 |
| `lab/jenkins/rollback.sh` | Kontrolleret rollback af Jenkins |
| `jenkins/helm-values.yaml` | Kubernetes- og deploymentlaget |
| `jenkins/casc/jenkins.yaml` | Jenkins-konfiguration gennem JCasC |
| `docs/bevis/` | Rå kørselsbeviser |
| `book/` | Genereret mdBook-output og ignoreret af git |

## Hoststier

| Sti | Betydning |
| --- | --- |
| `~/.kube/config` | Brugerens kubeconfig, mode `600` |
| `/etc/rancher/k3s/k3s.yaml` | k3s-genereret admin-kubeconfig |
| `/etc/rancher/k3s/` | k3s-konfiguration på hosten |
| `/var/lib/rancher/k3s/` | k3s' data- og runtimefiler |
| `/var/lib/rancher/k3s/storage/` | Oprettes først, når en PVC bindes |

## Kommandoer

| Kommando | Bemærkning |
| --- | --- |
| `kubectl …` | Bruger `~/.kube/config` og API'et på `127.0.0.1:6443` |
| `helm …` | Bruger samme kubeconfig og Helm-repoet `jenkins` |
| `mdbook build` | Bygger dokumentationen til `book/` |
| `sudo k3s crictl …` | Runtime-inspektion kræver interaktiv sudo |
| `sudo k3s ctr …` | Lavere niveaus containerd-inspektion kræver sudo |
| `systemctl status k3s` | Status på k3s-hosttjenesten |
| `journalctl -u k3s` | k3s' systemd-log |

`k3s crictl` uden `sudo` fejlede på den nuværende maskine med permission denied
til k3s' root-ejede runtimefiler. Det er derfor ikke en kommando, som en
ikke-interaktiv agent kan køre uden passwordless sudo.

## Kilder

- [Kubeconfig-bevis](../bevis/fase-0/kubeconfig.txt)
- [Referencevalidering 2026-12-08](../bevis/fase-0/reference-validation-2026-12-08.txt)
