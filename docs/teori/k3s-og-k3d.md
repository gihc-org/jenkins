# k3s og k3d

**Kort svar:** k3d er k3s pakket ind i Docker-containere. Denne maskine har
ingen Docker-daemon, begrænset RAM og behov for enkel, stabil lokal persistens.
Derfor kører k3s direkte på hosten som en systemd-tjeneste.

**Gælder for:** k3s `v1.37.3+k3s1` på Debian 13, verificeret 2026-12-05.

## Sådan hænger det sammen

k3d er ikke en alternativ Kubernetes-distribution. Det er k3s, hvor hver node
kører i en container, og hvor k3d bruger Docker-API'et til at oprette og styre
noderne. Spørgsmålet er derfor, om k3s skal køre direkte på hosten eller inde i
containere.

| Egenskab | k3s på hosten | k3d |
| --- | --- | --- |
| Runtime-afhængighed | Indbygget containerd | Docker-daemon eller kompatibel socket |
| Control plane | Host-process | Containeriseret node |
| Persistens | Hostens filsystem og `local-path` | Node-containerens filsystem, medmindre der konfigureres volumes |
| Flere noder på én maskine | Nej | Ja |
| Fejlsøgning | `systemctl`, `journalctl`, `sudo k3s crictl` | Ofte gennem containerlaget |

## I dette laboratorium

Der findes en podman-emulering af `docker`, men ingen daemon og ingen
`/var/run/docker.sock`. Selv om `command -v docker` derfor svarer, har k3d intet
Docker-API at kommunikere med. Fejlen viser sig først, når k3d forsøger at
oprette klyngen.

Det er muligt at pege `DOCKER_HOST` mod en podman-socket, men især rootless
podman kræver ekstra arbejde med cgroup-delegation og privilegerede mounts.
Det ville gøre containerlaget til endnu et system, som skal vedligeholdes og
fejlsøges.

RAM er også en bindende begrænsning. Maskinen har 3,7 GiB i alt og havde cirka
1 GiB ledig ved kontroltidspunktet. k3d lægger både en container-runtime og en
node-container med containerd oven på hinanden. k3s direkte på hosten har én
`k3s server`-proces, som indeholder API-server, scheduler,
controller-manager, kubelet og datastoren.

Jenkins' PVC leveres af `local-path-provisioner` og bliver en almindelig mappe
under `/var/lib/rancher/k3s/storage`. Den overlever genstarter og kan
sikkerhedskopieres som almindelige filer. I en standard k3d-klynge ligger
tilsvarende data i node-containerens filsystem, medmindre der er konfigureret
en volume. Sletter man klyngen, forsvinder Jenkins' historik, plugins og
credentials med den.

Netværket er også mere direkte med k3s på hosten. `bootstrap.sh --with-hosts`
peger lab-navnene mod `127.0.0.1`, og Traefik kan binde hostens porte direkte.
k3d skal have eksplicit portmapping. Nyere k3d-versioner kan ændre
nodeportmappinger efter oprettelsen, men muligheden afhænger af versionen. Det
er derfor en ekstra indirektion og et versionsafhængigt forhold, ikke det
afgørende argument.

## Hvornår k3d er det rigtige valg

k3d er et godt værktøj til:

- flere noder på én maskine og øvelser med taints, affinitet og drain;
- klynger, som bevidst skal kunne oprettes og smides væk hurtigt;
- test mod flere Kubernetes-versioner side om side;
- CI-jobs, hvor en midlertidig klynge er en del af testen.

Fælles for fordelene er, at der findes en fungerende container-daemon og
tilstrækkelig RAM. Det gør der ikke i denne opsætning.

## Relateret

- [Opret en lokal k3d-testklynge](../howto/opret-lokal-k3d-testklynge.md)
- [k3d kan ikke starte](../runbooks/k3d-kan-ikke-starte.md)
- [k3d-data forsvinder efter sletning](../runbooks/k3d-data-forsvinder-efter-sletning.md)
- [Port 80 eller 443 er optaget](../runbooks/port-80-eller-443-optaget.md)
