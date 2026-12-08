# Trin 6 – Forståelse og luk fasen

Tilbage til [Fase 0](index.md).

**Status:** Gennemført på erstatningsmaskinen 2026-12-05.

## Gør

Besvar spørgsmålene med egne ord, og kontrollér svarene mod beviset. De korte
svar nedenfor bevarer den personlige genkaldelse; den uddybende viden og
fejlfindingen ligger i de emneopdelte referencer.

## Forståelsesspørgsmål

### 1. Hvad er forskellen på containerd og Docker, og hvorfor har k3s ikke brug for en Docker-daemon?

**Kort svar:** Docker er en udviklerplatform oven på containerd. Kubernetes
bruger runtime-delen gennem CRI, og k3s har containerd indbygget. En separat
Docker-daemon ville derfor være et ekstra lag uden værdi for kubelet.

**Uddybning:** [Containerd og Docker](../../referencer/containerd-og-docker.md)

### 2. Hvad er `kubeconfig` for noget, og hvad peger `~/.kube/config` på efter bootstrap?

**Kort svar:** Kubeconfig er klientens adressebog og nøglering: clusters,
users og contexts. Bootstrap kopierer k3s' admin-kubeconfig til
`~/.kube/config`, og den peger på `https://127.0.0.1:6443`.

**Uddybning:** [Kubeconfig](../../referencer/kubeconfig.md)

### 3. Hvorfor er k3s et bedre valg end k3d på netop denne maskine?

**Kort svar:** k3d er k3s i Docker og kræver en daemon, som maskinen ikke har.
k3s på hosten bruger mindre RAM, bevarer PVC-data på hostens disk og giver en
fejlsøgning, der ligner en rigtig Kubernetes-node.

**Uddybning:** [k3s og k3d](../../referencer/k3s-og-k3d.md)

## Skriv

Rollback-dry-run og forståelsesspørgsmålene er gennemført 2026-12-05, og Fase 0
er dermed lukket. Logbogen og `PLAN.md` dokumenterer, at fasen er færdig.

## Læs om det

- k3s: <https://docs.k3s.io/>
- Kubernetes-grundbegreber:
  <https://kubernetes.io/docs/tutorials/kubernetes-basics/>
- Jenkins-handbogen (baggrund for resten): <https://www.jenkins.io/doc/book/>

## Relateret

- [Forrige trin](05-rollback-dry-run.md)
