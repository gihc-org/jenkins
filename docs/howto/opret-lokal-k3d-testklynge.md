# Opret en lokal k3d-testklynge

**Mål:** Oprette en midlertidig k3d-klynge til test på en maskine, som har en
fungerende Docker-kompatibel daemon og tilstrækkelig RAM.

Dette er ikke laboratoriets primære k3s-opsætning, og kommandoen skal ikke
køres på nuværende maskine uden først at løse Docker-afhængigheden.

## Forudsætninger

Kontrollér API-adgangen, ikke kun at CLI-programmet findes:

```bash
command -v docker
docker info
ls -l /var/run/docker.sock
```

En podman-emulering kan give et `docker`-program uden at give en
Docker-kompatibel daemon.

## Gør

Brug andre hostporte end det eksisterende k3s-laboratorium for at undgå konflikt:

```bash
k3d cluster create test-lab \
  -p "8088:80@loadbalancer" \
  -p "8443:443@loadbalancer"
```

## Verificér

```bash
k3d cluster list
kubectl config get-contexts
kubectl cluster-info
```

## Ryd op

En k3d-klynge og dens lokale data slettes med:

```bash
k3d cluster delete test-lab
```

Sletningen er destruktiv for data, som kun findes i den midlertidige klynge.

## Relateret

- [k3s og k3d](../teori/k3s-og-k3d.md)
- [k3d kan ikke starte](../runbooks/k3d-kan-ikke-starte.md)
- [k3d-data forsvinder efter sletning](../runbooks/k3d-data-forsvinder-efter-sletning.md)
