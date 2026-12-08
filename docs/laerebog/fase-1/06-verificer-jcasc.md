# Trin 6 – Bekræft at konfigurationen kommer fra git

Tilbage til [Fase 1](index.md).

**Status:** Ikke gennemført på erstatningsmaskinen.

## Gør

Kig på forsiden af Jenkins. Under overskriften står der:

> Jenkins-laboratorium (k3s) – konfiguration hentet fra jenkins/casc/jenkins.yaml i git.

Den tekst findes kun i `jenkins/casc/jenkins.yaml`. Er den der, har JCasC læst
filen. Tag et skærmbillede.

## Forventet

Teksten står der, og der er ingen JCasC-fejl i loggen:

```bash
kubectl logs -n jenkins -l app.kubernetes.io/component=jenkins-controller -c jenkins --tail=100 \
  > docs/bevis/fase-1/jcasc-logs.txt
grep -i 'error\|exception' docs/bevis/fase-1/jcasc-logs.txt | head
```

`-c jenkins` er nødvendig: podden har to containere, og uden den svarer kubectl
`a container name must be specified for pod jenkins-0, choose one of: [jenkins
config-reload]`. Sidecar'ens log er separat og er den, man kigger i, når en
*reload* driller frem for opstart:

```bash
kubectl logs -n jenkins -l app.kubernetes.io/component=jenkins-controller -c config-reload --tail=50
```

Vil du se kæden uden om UI'et, kan du følge teksten hele vejen: den står i
`jenkins/casc/jenkins.yaml` (git), ligger i ConfigMap'en `jenkins-jenkins-config-lab.yaml`,
og ender som fil i podden på `/var/jenkins_home/casc_configs/lab.yaml.yaml`:

```bash
kubectl exec -n jenkins jenkins-0 -c jenkins -- \
  grep -n systemMessage /var/jenkins_home/casc_configs/lab.yaml.yaml
```

## Hvorfor

Det er forskellen på at *have* en konfigurationsfil og at *bruge* den. Beviset
er, at teksten fra git dukker op i det kørende system. Læs mere om
[JCasC, credentials og sikkerhedsrealm](../../teori/jcasc-credentials-og-sikkerhed.md#beviset-konfigurationen-kommer-fra-git).

## Skriv

Skærmbillede i `docs/bevis/fase-1/` + log-filen.

## Relateret

- [How-to: Verificér JCasC](../../howto/verificer-jcasc.md)
- [Forrige trin](05-log-ind.md)
- [Næste trin](07-genopbyg-fra-git.md)
