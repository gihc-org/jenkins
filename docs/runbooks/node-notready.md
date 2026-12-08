# Node NotReady

**Symptom:** `kubectl get nodes` viser `NotReady`, eller nye pods bliver ikke
planlagt.

**Status:** Forberedt; ikke afprøvet som incident på erstatningsmaskinen.

**Relevant teori:**
[Kubernetes, k3s og runtime](../teori/kubernetes-k3s-og-runtime.md)

## Første kontrol

```bash
kubectl get nodes -o wide
kubectl describe node
systemctl status k3s
journalctl -u k3s --since "30 min ago"
```

Kontrollér også diskplads og hukommelse:

```bash
df -h
free -h
```

## Sandsynlige årsager

- k3s-tjenesten eller containerd er stoppet.
- Node-pressure på disk, hukommelse eller PID'er.
- Netværks- eller CNI-komponenter fungerer ikke.

## Afhjælpning

Ret den konkrete årsag, før tjenesten genstartes. En genstart af k3s må ikke
være første reaktion, fordi den kan skjule den oprindelige fejl.

## Verificér

```bash
kubectl get nodes
kubectl get pods -A
```

Noden skal igen være `Ready`, og systempods skal genetablere deres ønskede
tilstand.
