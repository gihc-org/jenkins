# Namespaces og endepunkter

**Verificeret:** 2026-12-08 på erstatningsmaskinen.

## Kubernetes

| Navn | Værdi |
| --- | --- |
| API-server | `https://127.0.0.1:6443` |
| Node og internal IP | `kristian-80xr`, `192.168.0.165` |
| Kubeconfig | `~/.kube/config` |
| Traefik | Kører som pod i `kube-system` |
| Traefik Service | `LoadBalancer`, hostporte 80 og 443 via k3s ServiceLB |
| Default StorageClass | `local-path` |

## Namespaces

Lab-namespaces:

- `gitea`
- `jenkins`
- `monitoring`
- `registry`
- `vault`

Systemnamespaces omfatter `default`, `kube-node-lease`, `kube-public` og
`kube-system`.

## Hosts

Følgende navne er lagt i `/etc/hosts`:

| Host | Nuværende status |
| --- | --- |
| `jenkins.lab.local` | Navnet findes; Jenkins-releasen findes endnu ikke på erstatningsmaskinen |
| `gitea.lab.local` | Navnet findes; Gitea er senere fase |
| `vault.lab.local` | Navnet findes; Vault er senere fase |
| `sonarqube.lab.local` | Navnet findes; kvalitetsgate er senere fase |

## Nuværende Jenkins-tilstand

| Ressource | Status 2026-12-08 |
| --- | --- |
| Helm-release `jenkins` | Findes ikke |
| Secret `jenkins-admin` | Findes ikke (`NotFound`) |
| PVC i namespace `jenkins` | Findes ikke |
| Ingress | Ingen ressourcer fundet |

`/var/lib/rancher/k3s/storage/` oprettes først, når den lokale provisioner får
en PVC at binde.

## Helm-releases

Følgende k3s-system-releases er installeret:

| Release | Namespace | Chart |
| --- | --- | --- |
| `gateway-api-crd` | `kube-system` | `gateway-api-crd-1.7.1` |
| `traefik-crd` | `kube-system` | `traefik-crd-41.6.101+up42.4.1` |
| `traefik` | `kube-system` | `traefik-42.4.101+up42.4.1` |

## Kilder

- [Namespaces](../bevis/fase-0/namespaces.txt)
- [Hosts](../bevis/fase-0/hosts.txt)
- [Kubeconfig](../bevis/fase-0/kubeconfig.txt)
- [Referencevalidering 2026-12-08](../bevis/fase-0/reference-validation-2026-12-08.txt)
