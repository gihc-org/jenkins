# Verificér JCasC

**Mål:** Bevise at Jenkins har læst konfigurationen fra
`jenkins/casc/jenkins.yaml`, og at config-reload kan anvendes.

**Forudsætninger:** Jenkins-podden er `2/2 Running`.

## Kontrollér den kørende konfiguration

Kig efter systembeskeden på Jenkins' forside, og gem et skærmbillede.

Se også filen inde i controlleren:

```bash
kubectl exec -n jenkins jenkins-0 -c jenkins -- \
  grep -n systemMessage /var/jenkins_home/casc_configs/lab.yaml.yaml
```

## Kontrollér controllerlog

```bash
kubectl logs -n jenkins -l app.kubernetes.io/component=jenkins-controller \
  -c jenkins --tail=100 > docs/bevis/fase-1/jcasc-logs.txt
grep -i 'error\|exception' docs/bevis/fase-1/jcasc-logs.txt | head
```

## Kontrollér reload-sidecar

```bash
kubectl logs -n jenkins -l app.kubernetes.io/component=jenkins-controller \
  -c config-reload --tail=50
```

## Forventet

Systembeskeden fra git vises i UI'et, og der er ingen relevant JCasC-fejl i
loggen. Manglende fejl alene er kun et svagt bevis; teksten i UI'et er det
stærke bevis.

## Lærebog

- [Fase 1, trin 6 – Verificér JCasC](../laerebog/fase-1/06-verificer-jcasc.md)
- [JCasC, credentials og sikkerhedsrealm](../teori/jcasc-credentials-og-sikkerhed.md)

## Relateret

- [JCasC reload fejler](../runbooks/jcasc-reload-fejler.md)
