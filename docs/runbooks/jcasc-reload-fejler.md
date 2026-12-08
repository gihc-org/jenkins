# JCasC reload fejler

**Symptomer:** Ændringer i `jenkins/casc/jenkins.yaml` slår ikke igennem, eller
`config-reload`-sidecar'en logger fejl.

**Status:** Forberedt; ikke afprøvet på erstatningsmaskinen.

**Relevant teori:**
[JCasC, credentials og sikkerhedsrealm](../teori/jcasc-credentials-og-sikkerhed.md)

## Første kontrol

```bash
helm status jenkins -n jenkins
kubectl get configmap -n jenkins | rg jenkins.*config
kubectl logs -n jenkins jenkins-0 -c config-reload --tail=100
kubectl logs -n jenkins jenkins-0 -c jenkins --tail=100
kubectl exec -n jenkins jenkins-0 -c jenkins -- \
  grep -n systemMessage /var/jenkins_home/casc_configs/lab.yaml.yaml
```

## Sandsynlige årsager

- JCasC-filen blev ikke sendt med `--set-file` ved seneste Helm-kørsel.
- Filen er ugyldig YAML eller bruger felter, som den installerede plugin ikke
  understøtter.
- Sidecar'en mangler adgang eller kan ikke kontakte Jenkins' reload-endpoint.
- Man kigger på en pod, som ikke er opdateret med den nye ConfigMap.

## Afhjælpning

Ret JCasC-filen, kør
[installer eller opdatér Jenkins](../howto/installer-eller-opdater-jenkins.md),
og følg sidecar-loggen. En `kubectl rollout restart` må kun bruges, når det er
fastslået, at problemet er, at podden ikke har observeret ændringen.

## Verificér

Brug [verificer JCasC](../howto/verificer-jcasc.md), og bekræft systembeskeden i
UI'et.

## Relateret

- [Jenkins CrashLoopBackOff](jenkins-crashloopbackoff.md)
