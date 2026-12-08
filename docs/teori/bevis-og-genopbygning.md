# Bevis og genopbygning fra git

**Gælder for:** Jenkins chart `5.9.68` og beviset under
`docs/bevis/fase-1/`.

## Sådan læser du `docs/bevis/fase-1/rendered.yaml`

Filen er et **snapshot af en kørsel**, ikke konfiguration. Den viser ikke, hvad
der *bør* være i klyngen — den viser, hvad Helm ville sende af sted, dengang
trinnet blev kørt.

Man behøver ikke læse 710 linjer for at orientere sig:

```bash
grep -n '^kind:' docs/bevis/fase-1/rendered.yaml   # hvad indeholder filen?
grep -n 'host: ' docs/bevis/fase-1/rendered.yaml   # ingressens hostnavn
```

`kind:`-linjerne giver indholdet: to ServiceAccounts, tre ConfigMaps (hvoraf én
er JCasC-filen), én PVC, to Roles og to RoleBindings (agent-scheduling og
casc-reload), to Services, en StatefulSet og en Ingress. Konkret værd at se
efter:

| Hvad | Hvorfor det er værd at se |
| --- | --- |
| `data: lab.yaml.yaml` | JCasC-filen ligger nu i chartets ConfigMap. Nøglen får et ekstra `.yaml`, fordi chartet selv tilføjer suffikset |
| `storageClassName: "local-path"` | PVC'en lander på k3s' indbyggede provisioner, ikke på en `hostPath` |
| `cpu: "2"` / `memory: 2Gi` | RAM-vagten: grænsen skal matche `helm-values.yaml`, ellers er values ikke nået frem |
| `host: "jenkins.lab.local"` | Ingressen peger på det navn, `/etc/hosts` skal kende |
| `image: … 2.580.1-jdk21` | At image-tagget blev det, du bad om (`jenkins`-containeren i StatefulSet'en) |
| `helm.sh/chart: jenkins-5.9.68` | Chart-versionen, altså den skabelon-udgave der blev oversat |

Filen er **ikke byte-stabil**: den sidste ressource er en `helm test`-pod, og
dens navn indeholder fire tilfældige tegn (`jenkins-ui-test-lhinx`). Renderer
man igen, ændrer den linje sig altid. En `git diff` på filen viser derfor
rutinemæssigt én ændret linje — filtrér den væk for at se de reelle ændringer:

```bash
helm template jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml' \
  > /tmp/rendered-ny.yaml
diff -u <(grep -v 'jenkins-ui-test-' docs/bevis/fase-1/rendered.yaml) \
        <(grep -v 'jenkins-ui-test-' /tmp/rendered-ny.yaml)
```

Filen må gerne committes: admin-credentials kommer fra en Secret, som kun
*refereres* ved navn (`existingSecret`), så der ligger ingen hemmeligheder i
renderet.

## Genopstå fra git alene

`rollback.sh --delete-data` fjerner Helm-releasen *og* PVC'en — altså
Jenkins-hjemmet med jobs, builds og historik. Derefter kører man præcis samme
`helm upgrade --install` som ved installationen, og det, der kommer op, kan ikke
komme andre steder fra end git: der er ingen gammel `JENKINS_HOME` tilbage at
arve fra.

Det er testen af hele fasens præmis. Så længe der lå data i PVC'en, kunne man
ikke vide, om konfigurationen kom fra filerne eller fra tidligere klik i UI'et.
Øvelsen er destruktiv, så den kræver `--dry-run` først og et bevidst valg om, at
der ikke er noget at tabe i laboratoriet.

## Luk fasen

Forståelsesspørgsmålene er ikke en formssag: de korte svar bevarer den
personlige genkaldelse, mens referencerne rummer den uddybende forklaring.
Logbogen svarer på *hvad og hvorfor*, `PLAN.md` holder status, og commit'en gør
fasen efterprøvelig i historikken.

## Relateret

- [Helm-chart og release](helm-chart-og-release.md)
- [Lærebog: trin 1 – Validér chartet](../laerebog/fase-1/01-render-helm-chart.md)
- [Lærebog: trin 7 – Genopbyg fra git](../laerebog/fase-1/07-genopbyg-fra-git.md)
