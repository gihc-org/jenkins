# Inspicér container-runtime

**Mål:** Se hvilke containere og images k3s' containerd faktisk bruger.

**Forudsætninger:** k3s kører på hosten.

`crictl`-kommandoerne kræver læseadgang til k3s' root-ejede runtimefiler. På
den nuværende maskine skal de derfor køres med interaktiv `sudo`; en
ikke-interaktiv agentproces kan ikke indtaste passwordet.

## Gør

Brug CRI-grænsefladen, når problemet skal ses i Kubernetes' navnerum:

```bash
sudo k3s crictl ps
sudo k3s crictl images
sudo k3s crictl logs <container-id>
```

`ctr` går uden om CRI og er normalt ikke det rigtige førstevalg ved
Kubernetes-fejlfinding. Den er nyttig ved image-import og lavere niveaus
fejlfinding:

```bash
sudo k3s ctr images import <image-arkiv>
```

## Forventet

`crictl ps` viser klyngens kørende containere, og `crictl images` viser de
images, som k3s' containerd kender. Et importeret image fremgår af
`crictl images`.

## Verificér

Krydsér med Kubernetes' syn:

```bash
kubectl get pods -A
sudo k3s crictl ps
```

En container, som Kubernetes viser som kørende, skal kunne findes gennem CRI.

## Relateret

- [Containerd og Docker](../teori/containerd-og-docker.md)
- [ImagePullBackOff](../runbooks/imagepullbackoff.md)
- [docker ps viser ikke klyngens containere](../runbooks/docker-ps-virker-ikke-paa-k3s.md)
