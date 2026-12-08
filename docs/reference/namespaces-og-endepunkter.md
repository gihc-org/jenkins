# Namespaces og endepunkter

**Verificeret:** 2026-12-04 på erstatningsmaskinen.

## Kubernetes

| Navn | Værdi |
| --- | --- |
| API-server | `https://127.0.0.1:6443` |
| Kubeconfig | `~/.kube/config` |
| Traefik | Kører som pod i `kube-system` |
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

## Kilder

- [Namespaces](../bevis/fase-0/namespaces.txt)
- [Hosts](../bevis/fase-0/hosts.txt)
- [Kubeconfig](../bevis/fase-0/kubeconfig.txt)
