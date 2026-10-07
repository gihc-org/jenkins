# Fase 0 – Miljø, git og grundlag ✅ færdig

Tilbage til [PLAN.md](../../PLAN.md). Denne fase er afsluttet og står som
historik; næste skridt står i [fase-1.md](fase-1.md).

Tilbage til [PLAN.md](../../PLAN.md). Svar på selvtest skrives direkte herunder.

## Mål

Et fungerende k3s-miljø og et git-repo, der kan rumme resten.

## Opgaver

- [x] `git init`
- [x] `./lab/k3s/bootstrap.sh --with-hosts`
- [x] Bekræftet med `kubectl get nodes`
- [x] Første commits lagt (se `git log --oneline`)
- [ ] Rollback afprøvet med `--dry-run` (se nedenfor)

Fang det sidste, så fasen er dokumenteret færdig:

```bash
mkdir -p docs/bevis/fase-0
kubectl get nodes            > docs/bevis/fase-0/nodes.txt
kubectl get pods -A          > docs/bevis/fase-0/pods.txt
helm version                 > docs/bevis/fase-0/helm-version.txt
git log --oneline            > docs/bevis/fase-0/git-log.txt
```

## Bevis

Beviset er **kørslen**, ikke scriptet: `docs/bevis/fase-0/nodes.txt` skal vise
noden som `Ready`, og `pods.txt` skal vise systempods som `Running`.

Skriv herunder hvad du lagde hvor:

- Nodes klar (Ready): `<indsæt>`
- Helm-version: `<indsæt>`

## Rollback

Fasen kan rulles tilbage med [lab/k3s/rollback.sh](../../lab/k3s/rollback.sh).
Den fjerner namespaces, `*.lab.local`-linjerne i `/etc/hosts`, den
k3s-genererede kubeconfig og til sidst selve k3s.

```bash
./lab/k3s/rollback.sh --dry-run     # se hvad der ville ske – kør altid denne først
./lab/k3s/rollback.sh --keep-k3s    # behold klyngen, fjern kun lab-namespaces + hosts
./lab/k3s/rollback.sh               # fuld rollback (spørger om bekræftelse)
```

Bevis for rollback: læg udskriften af `--dry-run` i
`docs/bevis/fase-0/rollback-dryrun.txt`, og skriv herunder hvad der skete:

- Dry-run gennemført: `<indsæt>`

## Selvtest

Svar med egne ord. Slå først op bagefter – hele pointen er, om du kan det uden.

1. Hvad er forskellen på containerd og Docker, og hvorfor har k3s ikke brug for
   en Docker-daemon?
   >
2. Hvad er `kubeconfig` for noget, og hvad peger `~/.kube/config` på efter
   bootstrap?
   >
3. Hvorfor er k3s et bedre valg end k3d på netop denne maskine?
   >

## Læs om det

- k3s: <https://docs.k3s.io/>
- Kubernetes-grundbegreber: <https://kubernetes.io/docs/tutorials/kubernetes-basics/>
- Jenkins-handbogen (baggrund for resten): <https://www.jenkins.io/doc/book/>
