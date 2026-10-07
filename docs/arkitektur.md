# Arkitektur

Kort notatbog om, hvordan laboratoriets k3s-klynge hænger sammen. Skrevet mens
tingene blev bygget, så begreber og beslutninger kan genlæses — og bruges til at
svare på selvtest-spørgsmålene i `docs/faser/`.

## Målarkitektur

```
                 ┌──────────────────────────── k3s (enkelt node) ─────────────────────────────┐
                 │                                                                            │
  git push ─────►│  Gitea ──webhook──► Jenkins controller (Helm + JCasC)                       │
  (in-cluster)   │                          │                                                  │
                 │                          ├─ kubernetes-plugin ──► Jenkins agent-pods        │
                 │                          │        (ephemære)      ├─ build image (Kaniko)   │
                 │                          │                         └─ kør tests (JUnit)    │
                 │                          ├─ SonarQube / lint ──► quality gate               │
                 │                          ├─ privat registry / Nexus                        │
                 │                          └─ Vault ──► hemmeligheder til pipelines            │
                 │                                                                            │
                 │  Ingress: jenkins.lab.local · gitea.lab.local · vault.lab.local             │
                 └────────────────────────────────────────────────────────────────────────────┘
```

Fase 1 bygger kun kassen i midten — Jenkins controlleren. Resten kommer i de
senere faser; se fase-tabellen i `PLAN.md`.

## Mappestruktur

```
.
├── PLAN.md               # kort overblik: mål, status, fase-tabel, krav, rollback
├── AGENTS.md             # instruktioner til coding agents
├── README.md
├── .gitignore
├── docs/
│   ├── arkitektur.md     # dette dokument
│   ├── logbog.md         # hvad blev gjort, og hvorfor
│   ├── faser/            # ét arbejdsark pr. fase: fase-0.md, fase-1.md, …
│   ├── bevis/            # fase-N/ med logs, renderede manifester, skærmbilleder
│   └── runbooks/         # fejlfindingstrin pr. game day (Fase 7)
├── lab/
│   ├── lib/common.sh     # delte hjælpefunktioner til alle lab-scripts
│   ├── k3s/              # bootstrap.sh + rollback.sh
│   └── jenkins/          # rollback.sh for Jenkins-deploymentet
├── jenkins/
│   ├── helm-values.yaml  # deployment-laget (Helm)
│   └── casc/jenkins.yaml # konfigurations-laget (JCasC)
├── pipelines/            # Jenkinsfiles pr. eksempelapp (Fase 2)
├── shared-library/       # Groovy shared library (Fase 2)
├── apps/                 # små eksempelapps som byggetarget (Fase 2)
└── tests/                # JenkinsPipelineUnit-tests (Fase 2)
```

Lokalt, men ikke versioneret: `Opslag` og `2026-09-22_ufst-2-jenkins.toml` er
personligt kildemateriale og er lagt i `.gitignore`.

## Noder og control plane i k3s

**En node er en maskine.** En Kubernetes-klynge består af en control plane, der
træffer beslutninger, og et antal noder, der udfører arbejdet. En pod bliver
altid placeret *på* en node — aldrig i tomme luft. Enkelt sagt: control plane er
hjernen, noderne er musklerne.

**I dette laboratorium er der præcis én node: denne laptop.** k3s er en
lettilgængelig distribution, hvor den samme maskine både kan være control plane
og worker, og det er derfor, node-kolonnen `ROLES` viser `control-plane`. Ved en
større opsætning ville man have separate control-plane-noder og worker-noder.

### Hvor komponenterne faktisk kører

| Komponent | Hvor | Kan ses med |
| --- | --- | --- |
| kube-apiserver, scheduler, controller-manager, etcd | Inde i processen `/usr/local/bin/k3s server` | `ps -ef \| grep '[k]3s server'` |
| kubelet | Samme proces (port 10250) | `ss -ltnp` |
| containerd | Indbygget i k3s, ikke systemd-unit'en `containerd` | `containerd-shim`-processer under `/var/lib/rancher/k3s/data/…` |
| coredns, traefik, metrics-server, local-path-provisioner | Rigtige pods i `kube-system` | `kubectl get pods -n kube-system` |
| Jenkins, Gitea, Vault … | Pods i deres egne namespaces (senere faser) | `kubectl get pods -A` |

Dette er den centrale forskel fra kind, minikube og Docker Desktop: der kører
control plane som containere, man kan se i `docker ps`. k3s kompilerer hele
control plane ind i én binær og kører den som host-processer, så den optræder
**aldrig** i `kubectl get pods`.

### Node-objektet i API'et

Noden findes også som et objekt i Kubernetes, og det er den registrering,
`kubectl get nodes` læser. Den indeholder bl.a.:

```
Name:                kristian-vivobook-go-e1504fa-e1504fa
Roles:               control-plane
Capacity/Allocatable: cpu 8 · memory 7378844Ki (~7 GiB) · pods 110 · ephemeral-storage ~486 GiB
Labels:              kubernetes.io/hostname, kubernetes.io/os=linux, kubernetes.io/arch=amd64,
                     node-role.kubernetes.io/control-plane=true, node.kubernetes.io/instance-type=k3s
Annotation:          alpha.kubernetes.io/provided-node-ip = 192.168.0.133
Kubelet Version:     v1.36.5+k3s1
Container Runtime:   containerd://2.3.4-k3s1.36
PodCIDR:             10.42.0.0/24
```

- **Capacity / Allocatable** er nodens resurser. Det er de tal, scheduleren
  lægger pods ind i forhold til — og grunden til, at laboratoriet sætter
  eksplicitte CPU-/hukommelsesgrænser: der er kun ~7 GiB at dele om.
- **Labels** er hvordan man vælger noder. `kubernetes.io/hostname` er unik,
  `node-role.kubernetes.io/control-plane` fortæller, at maskinen også er control
  plane. En `nodeSelector` i et pod-manifest matcher på netop disse labels.
- **PodCIDR** er det subnet, noden uddeler pod-IP'er fra. Alle pods på denne
  node ligger i `10.42.0.0/24` — derfor har coredns `10.42.0.2` og traefik
  `10.42.0.3`.
- **STATUS `Ready`** betyder, at kubelet melder ind, at noden er sund og kan
  tage imod nye pods. Er den `NotReady`, bliver der ikke planlagt nye pods.

### Fra en node til flere

Vil man have flere noder, installerer man k3s på endnu en maskine og peger den
mod den første. Så får man to `Ready`-linjer i `kubectl get nodes`, og
control plane og workers kan skilles ad. Det er den vej, opslaget kalder
"Rancher Kubernetes", og den hører til Fase 9 i `PLAN.md`.

### Sådan tjekker du det selv

```bash
kubectl get nodes -o wide             # node-listen
kubectl describe node                 # kapacitet, labels, pods, events
kubectl get pods -A -o wide           # NODE-kolonnen viser, hvor hver pod kører
ps -ef | grep '[k]3s server'          # control plane som host-proces
ss -ltnp | grep 6443                  # apiserver-lytteren
```
