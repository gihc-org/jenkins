# `docker ps` viser ikke klyngens containere

**Symptom:** `docker ps` viser ikke pods eller forventede containere.

**Forventet forklaring:** k3s bruger sin indbyggede containerd, ikke en separat
Docker-daemon.

**Relevant teori:**
[Containerd og Docker](../teori/containerd-og-docker.md)

## Første kontrol

Kontrollér Kubernetes og CRI i stedet:

```bash
kubectl get pods -A
sudo k3s crictl ps
sudo k3s crictl images
```

Det er ikke en fejl, at en podman-emulering af `docker` ikke deler image-store
eller runtime med k3s.

## Afhjælpning

Brug `sudo k3s crictl` til runtime-status og Kubernetes-kommandoer til pods.
Brug kun `sudo k3s ctr` ved image-import eller lavere niveaus fejlfinding.

## Verificér

Den container, Kubernetes viser som kørende, skal kunne findes gennem
`sudo k3s crictl ps`.

## Relateret

- [Inspicér container-runtime](../howto/inspicer-container-runtime.md)
