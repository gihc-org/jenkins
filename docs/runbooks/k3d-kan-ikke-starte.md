# k3d kan ikke starte

**Symptom:** k3d fejler, selv om kommandoen `docker` findes.

**Relevant teori:** [k3s og k3d](../teori/k3s-og-k3d.md)

## Første kontrol

```bash
command -v docker
docker info
ls -l /var/run/docker.sock
free -h
```

Kontrollér Docker-API'et, ikke kun CLI-programmet.

## Sandsynlig årsag

En podman-emulering kan give et `docker`-program uden en
Docker-kompatibel daemon eller socket. Det er tilfældet på den nuværende
laboratoriemaskine.

## Afhjælpning

Enten skal der etableres en fungerende Docker-kompatibel daemon med
tilstrækkelige rettigheder og RAM, eller også skal k3d ikke bruges på maskinen.

En podman-socket kan være mulig, men rootless podman kræver ekstra arbejde med
cgroup-delegation og mounts. Det er en bevidst platformændring, ikke en
fejlretning man udfører uden at vurdere konsekvenserne.

## Verificér

```bash
docker info
k3d cluster list
```

## Relateret

- [Opret en lokal k3d-testklynge](../howto/opret-lokal-k3d-testklynge.md)
