# Fase 1 – Jenkins på k3s med JCasC

Tilbage til [PLAN.md](../../PLAN.md). Svar på selvtest skrives direkte herunder.

## Mål

En Jenkins-controller, der kan genopstå fra git alene.

## Filerne (input, ikke bevis)

- `jenkins/helm-values.yaml` – **deployment-laget**: image, CPU/RAM, ingress,
  plugins, RBAC. Læses af Helm.
- `jenkins/casc/jenkins.yaml` – **konfigurations-laget**: Jenkins' egne
  indstillinger og den Kubernetes-cloud, der giver agent-pods. Læses af
  JCasC-pluginnet ved opstart.

## Kørslen (her bliver input til bevis)

```bash
helm repo add jenkins https://charts.jenkins.io
helm repo update

kubectl create secret generic jenkins-admin -n jenkins \
  --from-literal=jenkins-admin-user=admin \
  --from-literal=jenkins-admin-password="$(openssl rand -base64 18)"

helm upgrade --install jenkins jenkins/jenkins -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'

kubectl get pods -n jenkins -w
```

> Credentials-blokken i `jenkins/casc/jenkins.yaml` er allerede kommenteret ud.
> Den refererer `${REGISTRY_PASSWORD}`, og JCasC fejler ved opstart, hvis
> variablen ikke findes. Aktiver den i Fase 3, når det lokale registry kommer op.

## Opgaver

- [x] Verificér uden klynge: `helm template` (se bevis-kommandoen herunder)
- [ ] Installér og se controller-podden blive `Running`
- [ ] Se i loggen, at JCasC blev indlæst uden fejl
- [ ] Se systembeskeden fra git i UI'et (`jenkins.lab.local`)
- [ ] Genopstå fra nul: `helm uninstall jenkins -n jenkins`, installér igen, og
      bekræft at konfigurationen er identisk

## Bevis

```bash
mkdir -p docs/bevis/fase-1

helm template jenkins jenkins/jenkins -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml' \
  > docs/bevis/fase-1/rendered.yaml

kubectl get pods -n jenkins \
  > docs/bevis/fase-1/pods.txt

kubectl logs -n jenkins -l app.kubernetes.io/component=jenkins-controller --tail=100 \
  > docs/bevis/fase-1/jcasc-logs.txt
```

Skriv herunder hvad du lagde hvor:

- Renderede manifester (beviser at Helm accepterer values):
  `docs/bevis/fase-1/rendered.yaml` – 706 linjer, ingen fejl
- Pod-status: `<indsæt>`
- JCasC-log uden fejl: `<indsæt>`
- Genopbygning fra nul lykkedes: `<indsæt>`

## Rollback

Fasen kan rulles tilbage med [lab/jenkins/rollback.sh](../../lab/jenkins/rollback.sh).
Den afinstallerer Helm-releasen og bevarer som udgangspunkt PVC'en, så en ny
installation kan genoptage.

```bash
./lab/jenkins/rollback.sh --dry-run          # se hvad der ville ske
./lab/jenkins/rollback.sh                    # fjern release, behold Jenkins-hjem
./lab/jenkins/rollback.sh --delete-data      # fjern også PVC (sletter jobs og historik)
./lab/jenkins/rollback.sh --delete-namespace # fjern hele namespacet
```

Bevis for rollback: gem `--dry-run`-udskriften i
`docs/bevis/fase-1/rollback-dryrun.txt`, og noter her:

- Dry-run gennemført: `<indsæt>`
- Rigtig rollback gennemført (hvis du prøvede den): `<indsæt>`

## Selvtest

Svar med egne ord. Slå først op bagefter.

1. Hvilke dele af Jenkins kan JCasC konfigurere, og hvilke kan det ikke?
   >
2. Hvad sker der ved opstart, hvis JCasC-YAML'en er ugyldig?
   >
3. Hvorfor har vi `numExecutors: 0` på controlleren?
   >
4. Hvorfor står admin-password i en Secret og ikke i `helm-values.yaml`?
   >
5. Hvad betyder det, at vi bevidst *ikke* sætter `numExecutors` og
   `securityRealm` i `jenkins.yaml`?
   >

## Læs om det

- JCasC-plugin: <https://plugins.jenkins.io/configuration-as-code/>
- JCasC-dokumentation og demoer:
  <https://github.com/jenkinsci/configuration-as-code-plugin>
- **På din egen kørende Jenkins:** `https://jenkins.lab.local/configuration-as-code/reference`
  viser *alle* felter, netop din version understøtter. Det er den autoritative
  opslagsbog, når du skal skrive JCasC.
- Jenkins Helm chart: <https://github.com/jenkinsci/helm-charts>
- Kubernetes-plugin (agent-pods): <https://plugins.jenkins.io/kubernetes/>
