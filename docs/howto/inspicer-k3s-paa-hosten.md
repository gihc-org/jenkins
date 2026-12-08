# Inspicér k3s på hosten

**Mål:** Undersøge k3s-tjenesten, dens konfiguration og runtime direkte på
hosten.

**Forudsætninger:** Adgang til den maskine, hvor k3s kører.

## Gør

```bash
systemctl status k3s
journalctl -u k3s
ls /etc/rancher/k3s/
sudo k3s crictl ps
```

Start med de læsende kommandoer. Undgå at genstarte eller ændre
servicekonfigurationen, før årsagen er identificeret.

## Forventet

`systemctl status k3s` viser en aktiv tjeneste. Journalen viser opstartsforløb
og eventuelle fejl, og `crictl ps` viser containere gennem k3s' runtime.

## Verificér

Kontrollér også Kubernetes' syn på noden:

```bash
kubectl get nodes -o wide
kubectl get pods -A
```

## Relateret

- [Kubernetes, k3s og runtime](../teori/kubernetes-k3s-og-runtime.md)
