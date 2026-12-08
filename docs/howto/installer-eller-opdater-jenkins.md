# Installér eller opdatér Jenkins

**Mål:** Installere Jenkins-chartet eller opdatere den eksisterende release fra
den committede konfiguration.

**Forudsætninger:** Chartet kan renders, og `jenkins-admin` findes i namespace
`jenkins`.

## Kontrollér input

```bash
kubectl get secret jenkins-admin -n jenkins
helm repo list
```

Kør først
[render og valider chartet](render-og-valider-jenkins-chart.md), hvis values
eller JCasC er ændret.

## Gør

```bash
helm upgrade --install jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'
```

## Forventet

`STATUS: deployed`. `REVISION` kan være højere end 1, hvis release har været
opdateret før.

## Verificér

```bash
helm status jenkins -n jenkins > docs/bevis/fase-1/helm-install.txt
helm history jenkins -n jenkins
kubectl get pods -n jenkins -w
```

Afbryd watch med `Ctrl-C`, når `jenkins-0` er `2/2 Running`.

## Lærebog

- [Fase 1, trin 3 – Installér Jenkins](../laerebog/fase-1/03-installer-jenkins.md)
- [Fase 1, trin 4 – Verificér podden](../laerebog/fase-1/04-verificer-pod.md)

## Relateret

- [Helm-release fejler](../runbooks/helm-release-fejler.md)
- [Jenkins CrashLoopBackOff](../runbooks/jenkins-crashloopbackoff.md)
