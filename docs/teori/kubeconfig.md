# Kubeconfig

**Kort svar:** En kubeconfig er en klient-side YAML-fil, som fortæller, hvor
Kubernetes-API'et er, og hvilken identitet klienten bruger. I dette laboratorium
peger `~/.kube/config` på `https://127.0.0.1:6443` med k3s' indlejrede
admin-certifikat.

**Gælder for:** k3s/kubectl `v1.37.3`, verificeret 2026-12-05.

## Sådan hænger det sammen

Kubeconfig er ikke et Kubernetes-objekt. API-serveren kender ikke filen og har
ingen kopi af den. Den findes på klienten og læses af `kubectl`, Helm og andre
klienter, som skal tale med klyngen.

Filen har tre lister og en aktiv pegepind:

```yaml
clusters:        # hvor: server-URL og CA-certifikat
users:           # hvem: klientcertifikat og nøgle, token eller exec-plugin
contexts:        # parring: cluster, user og eventuelt default namespace
current-context: # den aktive parring
```

Et context er altså et navngivet "hvor" og "hvem". Det gør det muligt at skifte
mellem klynger og identiteter uden at ændre de enkelte kommandoer.

Klienten finder kubeconfig i denne rækkefølge:

1. `--kubeconfig <fil>` på den enkelte kommando.
2. `KUBECONFIG`, som kan være en kolonsepareret liste af filer, der flettes.
3. `~/.kube/config` som standard.

## I dette laboratorium

`lab/k3s/bootstrap.sh` afsnit 3 kopierer `/etc/rancher/k3s/k3s.yaml` til
`~/.kube/config` og sætter mode `600`. Kopien laves kun, hvis filen mangler
eller afviger fra k3s-filen ifølge `cmp -s`.

Den resulterende fil indeholder:

| Felt | Indhold |
| --- | --- |
| Cluster | `https://127.0.0.1:6443` og k3s' CA-certifikat via `certificate-authority-data` |
| User | Et indlejret admin-client-certifikat og en klientnøgle; ikke et token eller en ServiceAccount |
| Context | k3s' standardcontext `default` med namespacet `default` |

Beviset i `docs/bevis/fase-0/kubeconfig.txt` viser, at filen har mode
`-rw-------`, ejes af `kristiannj`, og at `kubectl config view --minify` giver
serveren `https://127.0.0.1:6443`.

### Hvorfor loopback?

k3s skriver `127.0.0.1` som standard. Kubeconfigen virker derfor kun fra selve
hosten og må ikke kopieres fra en anden maskine. Ekstern brug kræver et
passende TLS-SAN på API-serveren og en rettet server-URL.

### Hvorfor `--write-kubeconfig-mode 644`?

Uden indstillingen ejes `/etc/rancher/k3s/k3s.yaml` af root med mode `600`, og
bootstrapens `cp` ville kræve `sudo`. Med mode `644` kan lokale brugere læse
filer. Det er acceptabelt i dette enkeltbrugerlab, men ikke egnet til en delt
maskine, fordi indholdet giver cluster-admin-adgang.

## Jenkins og Kubernetes

En Jenkins-controller uden for klyngen skal have en kubeconfig eller et
ServiceAccount-token som credential for at kunne starte agent-pods. En
controller inde i klyngen bruger sin monterede ServiceAccount i stedet:

```text
/var/run/secrets/kubernetes.io/serviceaccount/token
/var/run/secrets/kubernetes.io/serviceaccount/ca.crt
```

Adgang til API-serveren er i begge tilfælde en credential på klienten, ikke en
egenskab ved klyngen.

## Relateret

- [Håndter flere kubeconfigs](../howto/haandter-flere-kubeconfigs.md)
- [Kubeconfig overskriver eller giver uventet adgang](../runbooks/kubeconfig-overskriver-eller-giver-uventet-adgang.md)
- [Kubeconfig-bevis](../bevis/fase-0/kubeconfig.txt)
