# Containerd og Docker

**Kort svar:** Docker er en udviklerplatform med CLI, image-build, netværk,
volumes og en daemon. Containerd er container-runtimeen, som håndterer images,
snapshots og containeres livscyklus. Kubernetes bruger runtime-delen gennem
CRI, og k3s har containerd indbygget.

**Gælder for:** k3s `v1.37.3+k3s1`, verificeret 2026-12-05.

## Sådan hænger det sammen

Docker bruger selv containerd under motorhjelmen. Containerd er derfor ikke et
alternativ til Docker på samme niveau, men den del af stakken som Kubernetes har
brug for:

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

Den installerede k3s `v1.37.3` har fortsat `--docker` som en eksperimentel
option, som bruger `cri-dockerd` i stedet for containerd. Det er ikke den
ønskede opsætning i dette laboratorium.

## Relateret

- [Inspicér container-runtime](../howto/inspicer-container-runtime.md), som
  kræver interaktiv `sudo` på den nuværende maskine
- [ImagePullBackOff](../runbooks/imagepullbackoff.md)
- [docker ps viser ikke klyngens containere](../runbooks/docker-ps-virker-ikke-paa-k3s.md)
- [Nodebevis: containerd-runtime](../bevis/fase-0/nodes.txt)
