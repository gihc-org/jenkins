# TODO — indgang for en ny session

Den autoritative projektstatus står i [`PLAN.md`](PLAN.md). Denne fil er kun
indgangen for næste session: næste handling, kendte fælder og en start-prompt.

## Næste skridt

**Fase 1, trin 2:** Opret throwaway-secret'en `jenkins-admin` i namespacet
`jenkins`.

Dokumentationsmigreringen er afsluttet. `trunk` står på `f295db5`, og GitHub
Actions-workflowen **Documentation** er grøn:
<https://github.com/gihc-org/jenkins/actions/runs/48176550621>.

Følg den kanoniske procedure i
[`docs/laerebog/fase-1/02-opret-admin-secret.md`](docs/laerebog/fase-1/02-opret-admin-secret.md).

### Kontrollér først

```bash
git status --short --branch
kubectl get namespace jenkins
kubectl get secret jenkins-admin -n jenkins
```

Forventet:

- branch er `trunk`, og arbejdstræet er rent;
- namespacet `jenkins` er `Active`;
- Secret'en findes ikke (`NotFound`);
- Jenkins-release, PVC og ingress findes heller ikke på erstatningsmaskinen.

### Gør

```bash
kubectl create secret generic jenkins-admin -n jenkins \
  --from-literal=jenkins-admin-user=admin \
  --from-literal=jenkins-admin-password="$(openssl rand -base64 18)"
```

### Bevis

Gem kun nøglenavnene, aldrig passwordværdien:

```bash
kubectl get secret jenkins-admin -n jenkins \
  -o go-template='{{range $k,$v := .data}}{{$k}}{{"\n"}}{{end}}' \
  > docs/bevis/fase-1/secret-keys.txt
```

Filen skal vise:

```text
jenkins-admin-user
jenkins-admin-password
```

### Afslut trinnet

1. Opdater trin 2 i
   [`docs/laerebog/fase-1/index.md`](docs/laerebog/fase-1/index.md) og
   [`02-opret-admin-secret.md`](docs/laerebog/fase-1/02-opret-admin-secret.md).
2. Skriv en kort, datoateret note i
   [`docs/historik/logbog.md`](docs/historik/logbog.md). Passwordet må ikke
   nævnes.
3. Kør `./scripts/check-docs.sh`.
4. Commit med en fasepræfikset besked, fx
   `fase 1: opret admin-secret på erstatningsmaskinen`.

## Aktuel status

- Fase 0 er færdig og lukket 2026-12-05.
- Node `kristian-80xr` er `Ready` med k3s/kubectl `v1.37.3` og containerd
  `2.3.7-k3s1`.
- Helm er `v3.22.1`, og Jenkins-chart `5.9.68` er tilføjet som Helm-repo.
- De fem lab-namespaces findes.
- Der findes ingen `jenkins-admin`-secret, Jenkins-PVC, Ingress eller
  Jenkins-release på erstatningsmaskinen.
- Fase 1, trin 1 er genskabt på erstatningsmaskinen: chartet renderer med
  controller `2.580.1-jdk21`.
- Den gamle maskines trin 1–5 er historik og skal ikke bruges som bevis for den
  aktuelle maskine.

## Kendte fælder

- `kubectl get pods -n jenkins -w` blokerer, indtil du trykker `Ctrl-C`.
- `~/.kube/config` er host-lokal og må ikke kopieres fra en anden maskine.
- `lab/k3s/rollback.sh --keep-k3s` bevarer k3s, men sletter stadig
  lab-namespaces og dermed Helm-releases.
- `lab/jenkins/rollback.sh --delete-data` er destruktivt og sletter
  Jenkins-hjemmet med jobs, builds og historik. Vis altid `--dry-run` først, og
  få eksplicit godkendelse.
- Credentials-blokken i `jenkins/casc/jenkins.yaml` er kommenteret ud. Den må
  først aktiveres, når den nødvendige credential findes i Fase 3.
- `docs/bevis/fase-1/rendered.yaml` er ikke byte-stabil på grund af Helm-testens
  tilfældige podnavn. Filtrér den linje væk ved diff.
- `sudo k3s crictl` kræver interaktiv password på denne maskine. Brug
  ikke-interaktive runtimefakta fra node-output, eller lad ejeren køre
  kommandoen.
- Maskinen har kun cirka 0,8 GiB tilgængelig RAM ved seneste kontrol. Tjek
  `free -h`, og luk tunge programmer før Jenkins startes.
- Der findes ingen Docker-daemon. Image-builds skal senere ske med Kaniko eller
  BuildKit i pods.
- Agentens sandkasse har som standard ikke adgang til internettet eller k3s-API'et
  på `127.0.0.1:6443`. Read-only klyngekald kan kræve midlertidig godkendelse.
- Commit-hook tilføjer traileren `Assisted-by: Codex (deepseek-flash)`.

## Start-prompt til næste session

> *"Læs `~/projects/jenkins/PLAN.md`, `TODO.md`, `README.md`,
> `docs/laerebog/fase-1/index.md`, `docs/laerebog/fase-1/02-opret-admin-secret.md`,
> `docs/howto/opret-jenkins-admin-secret.md` og eventuelt relevant teori, før du
> ændrer noget. Tjek først `git status`: arbejd på `trunk`, og start kun med et
> rent arbejdstræ. `trunk` står på `f295db5`, og dokumentations-CI er grøn.*
>
> *Aktuel klynge: Debian 13, x86_64, cirka 3,7 GiB RAM. Noden `kristian-80xr`
> er `Ready` med k3s/kubectl `v1.37.3`, containerd `2.3.7-k3s1` og Helm
> `v3.22.1`. De fem lab-namespaces findes. Der findes ingen `jenkins-admin`-secret,
> Jenkins-PVC, Ingress eller Jenkins-release på erstatningsmaskinen.*
>
> *Næste opgave er Fase 1, trin 2: kontrollér, at namespacet `jenkins` findes,
> og at `jenkins-admin` ikke findes. Opret derefter en throwaway Secret med
> `jenkins-admin-user=admin` og et tilfældigt password via `openssl`. Gem kun
> bevis for nøglenavnene i `docs/bevis/fase-1/secret-keys.txt`. Passwordværdien
> må aldrig i terminalreferat, git eller dokumentation.*
>
> *Afslut med opdateret trinstatus, en kort note i `docs/historik/logbog.md`,
> `./scripts/check-docs.sh` og et commit med fasepræfiks. Spørg om lov, før
> nogen form for rigtig rollback køres. Arbejd ét skridt ad gangen med
> Gør / Forventet / Hvorfor / Skriv, og behandl kørslen som beviset."*
