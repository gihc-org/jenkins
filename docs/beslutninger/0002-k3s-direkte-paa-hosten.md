# ADR 0002: k3s direkte på hosten frem for k3d

**Status:** Vedtaget 2026-12-05

**Fase:** Fase 0 – miljø og grundlag

## Kontekst

Laboratoriet skal køre på en enkelt Debian-maskine med cirka 3,7 GiB RAM.
Maskinen har ikke en fungerende Docker-daemon; `docker` er en podman-emulering
uden den socket, som k3d kræver. Miljøet skal samtidig bevare lokale data på en
forudsigelig måde.

## Beslutning

k3s kører direkte på hosten som systemd-tjeneste. Laboratoriet bruger k3s'
indbyggede containerd og `local-path` til persistens. k3d bruges kun som en
midlertidig testmulighed på en maskine med en fungerende Docker-kompatibel
daemon.

## Alternativer

- **k3d:** Godt til flere noder og hurtige, midlertidige klynger, men kræver en
  Docker-kompatibel socket og ekstra containerlag.
- **kind/minikube:** Samme overordnede problemstilling, og ikke valgt på grund
  af runtimekrav og ressourceforbrug.

## Konsekvenser

- Control plane og datastore er host-processer og optræder ikke som pods.
- Jenkins' PVC kan bevares som en mappe på hostens disk.
- Der er kun én node, indtil Fase 9 eventuelt tilføjer flere.
- Runtime-inspektion sker gennem `sudo k3s crictl`, fordi runtimefilerne er
  root-ejede.

## Verifikation

- [Kubernetes, k3s og runtime](../teori/kubernetes-k3s-og-runtime.md)
- [k3s og k3d](../teori/k3s-og-k3d.md)
- [Nodebevis](../bevis/fase-0/nodes.txt)
- [Reference: versioner og images](../reference/versioner-og-images.md)

## Hvornår skal beslutningen tages op igen?

Hvis der kommer en fungerende Docker-daemon, behov for flere lokale noder, eller
hvis RAM- og diskkapaciteten ændrer sig væsentligt.
