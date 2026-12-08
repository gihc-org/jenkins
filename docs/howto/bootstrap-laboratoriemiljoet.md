# Bootstrap laboratoriemiljøet

**Mål:** Oprette eller reparere k3s, Helm, namespaces, kubeconfig og
`*.lab.local`-poster på en ny maskine.

**Forudsætninger:** Linux med Bash og `systemd`, `sudo`, netadgang, `curl`,
`openssl`, `git` og `kubectl`.

## Kontrollér værktøjer

```bash
command -v curl openssl git kubectl
kubectl version --client
git status
```

## Kør bootstrap

```bash
export PATH="$HOME/.local/bin:$PATH"
git config core.hooksPath .githooks
./lab/k3s/bootstrap.sh --with-hosts
```

Scriptet er idempotent og installerer k3s og Helm, hvis de mangler. Det opretter
de fem lab-namespaces og kopierer k3s' kubeconfig til `~/.kube/config`.

## Verificér

```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get namespaces
kubectl config view --minify
rg -n 'lab\.local|Jenkins-laboratorium' /etc/hosts
```

Noden skal være `Ready`, systempods skal køre, de fem lab-namespaces skal være
`Active`, og kubeconfig skal pege på `https://127.0.0.1:6443`.

## Vigtigt

Bootstrap installerer ikke Jenkins. Tomme lab-namespaces og `No resources found`
i `jenkins` er derfor forventet.

## Lærebog

- [Fase 0, trin 2 – Bootstrap k3s](../laerebog/fase-0/02-bootstrap-k3s.md)

## Relateret

- [Kubernetes-API utilgængeligt](../runbooks/kubernetes-api-utilgaengeligt.md)
- [Node NotReady](../runbooks/node-notready.md)
