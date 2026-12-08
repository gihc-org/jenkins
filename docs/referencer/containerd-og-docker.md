# Containerd og Docker

**Kort svar:** Docker er en udviklerplatform med CLI, image-build, netværk,
volumes og en daemon. Containerd er container-runtimeen, som håndterer images,
snapshots og containeres livscyklus. Kubernetes bruger runtime-delen gennem
CRI, og k3s har containerd indbygget.

**Verificeret:** 2026-12-05 · k3s `v1.37.3+k3s1`

## Sådan hænger det sammen

Docker bruger selv containerd under motorhjelmen. Containerd er derfor ikke et
alternativ til Docker på samme niveau, men den del af stakken som Kubernetes
har brug for:

```text
docker CLI → dockerd → containerd → runc → container
kubelet    → CRI     → containerd → runc → container
```

`runc` er den egentlige OCI-runtime, som starter containeren. Containerd henter
og udpakker images, håndterer snapshots og koordinerer runtime-processen.

Kubelet taler med container-runtimes gennem CRI, Container Runtime Interface.
Containerd implementerer CRI direkte. Docker gør ikke og krævede tidligere
oversætterlaget `dockershim`, som blev fjernet fra Kubernetes i 1.24. Ønsker man
Docker som runtime i dag, skal `cri-dockerd` installeres separat.

k3s har containerd indbygget. Den starter sin egen containerd og taler CRI med
den over en unix socket. En separat `dockerd` ville være et ekstra lag med
build-værktøj, compose og andre funktioner, som kubelet ikke bruger.

## I dette laboratorium

Maskinen har en podman-emulering af `docker`, men ingen Docker-daemon og ingen
`/var/run/docker.sock`. k3s' containerd er derfor den runtime, som klyngen
bruger. Det er også årsagen til, at image-builds senere skal ske med fx Kaniko
eller BuildKit i pods frem for `docker build` på hosten.

Brug `k3s crictl` til fejlfinding i Kubernetes' runtime:

```bash
k3s crictl ps
k3s crictl images
k3s crictl logs <container-id>
```

`ctr` findes også, men går uden om CRI og er normalt ikke det rigtige
førstevalg, når problemet skal ses i Kubernetes' navnerum og sandbox-kontekst.

## Symptomer og fælder

### `ImagePullBackOff`

Et image, der er bygget lokalt, ligger ikke automatisk i containerd. Images
skal gøres tilgængelige gennem et registry eller importeres i den containerd,
som klyngen bruger. Containerd deler ikke image-store med en eventuel separat
Docker- eller podman-installation.

```bash
k3s ctr images import <image-arkiv>
k3s crictl images
```

### `docker ps` viser ikke klyngens containere

Det er forventet. Klyngen bruger k3s' containerd, ikke en Docker-daemon. Brug
`k3s crictl` eller Kubernetes-kommandoer som `kubectl get pods` og
`kubectl describe pod`.

### Compose og Docker-netværk kan ikke genbruges

OCI-images er kompatible mellem runtimes, men Docker Compose, Docker-netværk og
andre dele af udviklerplatformen er ikke Kubernetes' runtime-interface.
Overførsel af et image betyder derfor ikke, at den omkringliggende
Docker-opsætning kan overføres direkte.

## Kommandoer

```bash
# Runtime-status gennem CRI
k3s crictl ps
k3s crictl images

# Containerd direkte; nyttigt ved import og lavere niveaus fejlfinding
k3s ctr images import <image-arkiv>
```

Den installerede k3s `v1.37.3` har fortsat `--docker` som en eksperimentel
option, som bruger `cri-dockerd` i stedet for containerd. Det er ikke den
ønskede opsætning i dette laboratorium.

## Kort forklaring

Docker er developer-platformen oven på containerd. Kubernetes har brug for
runtime-delen, og den taler CRI direkte. `dockershim` blev fjernet i 1.24, så
en Docker-daemon er ekstra overhead på en k3s-node.

## Verifikation og kilder

- [Fase 0, forståelsesspørgsmål 1](../laerebog/fase-0/06-forstaaelse-og-luk-fasen.md)
- [Nodebevis: containerd-runtime](../bevis/fase-0/nodes.txt)
- [Arkitektur og runtime-lag](../arkitektur.md)
- [k3s-dokumentation](https://docs.k3s.io/)

## Relaterede dokumenter

- [k3s og k3d](k3s-og-k3d.md)
- [Kubeconfig](kubeconfig.md)
