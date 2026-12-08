# Jenkins CrashLoopBackOff

**Symptomer:** `jenkins-0` viser `CrashLoopBackOff`, `Error` eller gentagne
restarts.

**Status:** Forberedt; ikke afprøvet på erstatningsmaskinen.

**Relevant teori:**
[JCasC, credentials og sikkerhedsrealm](../teori/jcasc-credentials-og-sikkerhed.md)

## Første kontrol

```bash
kubectl get pod jenkins-0 -n jenkins
kubectl describe pod jenkins-0 -n jenkins
kubectl logs -n jenkins jenkins-0 -c jenkins --tail=200
kubectl logs -n jenkins jenkins-0 -c jenkins --previous --tail=200
kubectl logs -n jenkins jenkins-0 -c config-reload --tail=100
```

Kontrollér også PVC og Secret:

```bash
kubectl get pvc,secret -n jenkins
```

## Sandsynlige årsager

- Ugyldig JCasC-YAML eller en JCasC-komponent, som versionen ikke kender.
- Manglende eller forkert formet `jenkins-admin`-secret.
- PVC eller plugin-mappe kan ikke bruges.
- Plugin-download eller image-start fejler.
- Ressourcegrænser er for små til controlleren.

## Afhjælpning

Ret den konkrete årsag i chart-values, JCasC eller Secret. Brug
[render og validér Jenkins-chartet](../howto/render-og-valider-jenkins-chart.md),
før release opdateres igen. Slet ikke `JENKINS_HOME` som fejlfinding; det
fjerner jobs og historik.

## Verificér

```bash
kubectl rollout status statefulset/jenkins -n jenkins --timeout=5m
kubectl get pod jenkins-0 -n jenkins
```

Podden skal ende som `2/2 Running` med stabile restarts.

## Relateret

- [Helm-release fejler](helm-release-fejler.md)
- [JCasC reload fejler](jcasc-reload-fejler.md)
