# Fase 1 – Jenkins på k3s med JCasC

← [PLAN.md](../../PLAN.md) · **Status: i gang** · Næste: trin 2

**Målet med fasen:** Jenkins kører i klyngen, og hele dets konfiguration kommer
fra git via JCasC. Når fasen er slut, kan vi slette deploymentet og bygge det op
igen fra git alene — uden at klikke i UI'et.

## De to filer (input, ikke bevis)

| Fil | Lag | Hvem læser den |
| --- | --- | --- |
| `jenkins/helm-values.yaml` | Deployment: image, CPU/RAM, ingress, plugins, RBAC | Helm |
| `jenkins/casc/jenkins.yaml` | Konfiguration: Jenkins' egne indstillinger og agent-cloud | JCasC ved opstart |

Du "kører" ikke YAML-filerne direkte. Helm oversætter den første til
Kubernetes-ressourcer, og JCasC-pluginnet læser den anden, når Jenkins starter.
Det er kørslen, der er beviset.

---

## Trin 1 – Validér konfigurationen uden en klynge ✅ (2026-10-07)

**Gør**

```bash
helm template jenkins jenkins/jenkins -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml' \
  > docs/bevis/fase-1/rendered.yaml
```

**Forventet:** ingen fejl, og en fil med ~700 linjer YAML.

**Hvorfor:** `helm template` er en tør kørsel. Den fanger fejl i values, før
noget rammer klyngen — fx plugin-konflikten, vi fandt her.

**Skriv:** `docs/bevis/fase-1/rendered.yaml` (706 linjer, ingen fejl).

## Trin 2 – Opret admin-secret'en ⬜

**Gør**

```bash
kubectl create secret generic jenkins-admin -n jenkins \
  --from-literal=jenkins-admin-user=admin \
  --from-literal=jenkins-admin-password="$(openssl rand -base64 18)"
```

**Forventet:** `secret/jenkins-admin created`.

**Hvorfor:** chartet henter admin-brugeren fra denne secret
(`controller.admin.existingSecret` i `helm-values.yaml`), så passwordet aldrig
står i git. Det er samme mønster som opslagets sikkerhedskrav.

**Skriv:** notér i `docs/logbog.md` at secret'en er oprettet — men **ikke**
passwordet. Hent det frem sådan, når du skal logge ind:

```bash
kubectl get secret jenkins-admin -n jenkins \
  -o jsonpath='{.data.jenkins-admin-password}' | base64 -d; echo
```

## Trin 3 – Installér Jenkins ⬜

**Gør**

```bash
helm upgrade --install jenkins jenkins/jenkins -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'
```

**Forventet:** `STATUS: deployed` og `REVISION: 1`.

**Hvorfor:** `upgrade --install` betyder "opret hvis den ikke findes, opdater
hvis den gør" — samme kommando kan køres igen og igen. Det er derfor,
konfigurationen kan leve i git.

**Skriv:**

```bash
helm status jenkins -n jenkins > docs/bevis/fase-1/helm-install.txt
```

## Trin 4 – Se podden blive klar ⬜

**Gør**

```bash
kubectl get pods -n jenkins -w
```

Tryk `Ctrl-C`, når podden er `Running`.

**Forventet:** `jenkins-0` går gennem et par init-containere og ender som
`2/2 Running`. Det tager typisk 1–3 minutter. `Init:0/1` og
`PodInitializing` undervejs er helt normalt.

**Hvorfor:** Jenkins er et `StatefulSet`, ikke en almindelig Deployment. Det
giver podden et fast navn og en fast PVC, så jobs og historik overlever en
genstart — men det betyder også, at den starter langsommere end en simpel pod.

**Skriv:**

```bash
kubectl get pods -n jenkins > docs/bevis/fase-1/pods.txt
```

## Trin 5 – Log ind i UI'et ⬜

**Gør:** hent passwordet (kommandoen fra trin 2), og åbn
<http://jenkins.lab.local> i browseren. Log ind med `admin` og passwordet.

Virker `lab.local` ikke (fx hvis `/etc/hosts` mangler posterne), så brug
port-forwarding i stedet:

```bash
kubectl port-forward -n jenkins svc/jenkins 8080:8080
# åbn derefter http://localhost:8080
```

**Forventet:** Jenkins' forside.

**Hvorfor:** `lab.local`-navnene kommer fra `/etc/hosts`, som `bootstrap.sh
--with-hosts` lagde ind. Port-forward er den samme vej ind, uden om ingressen —
god at kende, når ingressen driller.

## Trin 6 – Bekræft at konfigurationen kommer fra git ⬜

**Gør:** kig på forsiden af Jenkins. Under overskriften står der:

> Jenkins-laboratorium (k3s) – konfiguration hentet fra jenkins/casc/jenkins.yaml i git.

Den tekst findes kun i `jenkins/casc/jenkins.yaml`. Er den der, har JCasC læst
filen. Tag et skærmbillede.

**Forventet:** teksten står der, og der er ingen JCasC-fejl i loggen:

```bash
kubectl logs -n jenkins -l app.kubernetes.io/component=jenkins-controller --tail=100 \
  > docs/bevis/fase-1/jcasc-logs.txt
grep -i 'error\|exception' docs/bevis/fase-1/jcasc-logs.txt | head
```

**Hvorfor:** det er forskellen på at *have* en konfigurationsfil og at
*bruge* den. Beviset er, at teksten fra git dukker op i det kørende system.

**Skriv:** skærmbillede i `docs/bevis/fase-1/` + log-filen.

## Trin 7 – Bevis: genopstå fra git alene ⬜

**Gør**

```bash
./lab/jenkins/rollback.sh --delete-data      # fjerner release OG Jenkins-hjem
helm upgrade --install jenkins jenkins/jenkins -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'
kubectl get pods -n jenkins -w
```

**Forventet:** Jenkins kommer op igen med samme konfiguration. Da Jenkins-hjemmet
blev slettet, er der ingen jobs tilbage — det, der kommer op, kommer udelukkende
fra git.

**Hvorfor:** det er selve definitionen på JCasC. Kan systemet genopstå uden
menneskelige indgreb i UI'et, er konfigurationen virkelig kode. Samtidig afprøver
du fasens rollback, som Definition of Done kræver.

**Skriv:** notér resultatet i logbogen.

## Trin 8 – Luk fasen ⬜

**Gør**

1. Svar på selvtest-spørgsmålene nedenfor — med egne ord, i dette dokument.
2. Skriv en linje i `docs/logbog.md` om hvad der blev gjort og hvorfor.
3. Sæt status i `PLAN.md` for Fase 1 til `færdig`.
4. Commit: `git commit -m "fase 1: Jenkins kører med JCasC fra git"`

**Hvorfor:** fasen er ikke dokumenteret, fordi den virker — den er dokumenteret,
når nogen kan læse bagefter hvad der blev gjort, hvorfor, og hvordan det blev
bevist.

---

## Selvtest

Svar herunder, med egne ord, uden at slå op først.

1. Hvilke dele af Jenkins kan JCasC konfigurere, og hvilke kan det ikke?
   >
2. Hvad sker der ved opstart, hvis JCasC-YAML'en er ugyldig?
   >
3. Hvordan fandt vi plugin-konflikten i trin 1, og hvorfor havde det været
   sværere at finde uden `helm template`?
   >
4. Hvorfor har controlleren `numExecutors: 0`?
   >
5. Hvorfor står admin-password i en Secret og ikke i `helm-values.yaml`?
   >
6. Hvad betyder det, at vi bevidst *ikke* sætter `numExecutors` og
   `securityRealm` i `jenkins.yaml`?
   >

## Læs om det

- JCasC-plugin: <https://plugins.jenkins.io/configuration-as-code/>
- JCasC-dokumentation og demoer:
  <https://github.com/jenkinsci/configuration-as-code-plugin>
- **På din egen kørende Jenkins:**
  `https://jenkins.lab.local/configuration-as-code/reference` viser *alle*
  felter, netop din version understøtter. Det er den autoritative opslagsbog, når
  du skal skrive JCasC.
- Jenkins Helm chart: <https://github.com/jenkinsci/helm-charts>
- Kubernetes-plugin (agent-pods): <https://plugins.jenkins.io/kubernetes/>
