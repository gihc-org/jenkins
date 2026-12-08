# Dokumentationsdækning

**Gennemgået:** 2026-12-08 for Fase 0 og Fase 1.

Denne oversigt kontrollerer, at hver praktisk opgave og hvert kendte symptom i
de aktive faser har en relevant dokumenttype. **Verificeret** betyder, at
indholdet bygger på en faktisk kørsel på erstatningsmaskinen. **Forberedt**
betyder, at kommandoer og forventninger er dokumenteret, men at scenariet endnu
ikke er afprøvet på den nuværende maskine.

## Fase 0

| Område | Opgave eller symptom | Dokument | Status |
| --- | --- | --- | --- |
| Miljø | Bootstrap k3s, Helm, namespaces og hosts | [Bootstrap laboratoriemiljøet](../howto/bootstrap-laboratoriemiljoet.md) | Verificeret |
| Bevis | Gem rå output fra en verifikation | [Indsaml kørselsbevis](../howto/indsaml-bevis.md) | Verificeret |
| Rollback | Se og udfør k3s-rollback kontrolleret | [Rul k3s-laboratoriet tilbage](../howto/rul-k3s-laboratoriet-tilbage.md) | Verificeret med dry-run |
| Runtime | Inspicér containerd gennem CRI | [Inspicér container-runtime](../howto/inspicer-container-runtime.md) | Verificeret |
| Adgang | Håndtér flere kubeconfigs | [Håndter flere kubeconfigs](../howto/haandter-flere-kubeconfigs.md) | Verificeret |
| Drift | Undersøg k3s direkte på hosten | [Inspicér k3s på hosten](../howto/inspicer-k3s-paa-hosten.md) | Verificeret |
| Symptom | Noden er `NotReady` | [Node NotReady](../runbooks/node-notready.md) | Forberedt |
| Symptom | API-serveren kan ikke kontaktes | [Kubernetes-API utilgængeligt](../runbooks/kubernetes-api-utilgaengeligt.md) | Forberedt |
| Symptom | Et image kan ikke hentes | [ImagePullBackOff](../runbooks/imagepullbackoff.md) | Forberedt |
| Symptom | Kubeconfig giver uventet adgang | [Kubeconfig-problem](../runbooks/kubeconfig-overskriver-eller-giver-uventet-adgang.md) | Verificeret kildegrundlag |

## Fase 1

| Område | Opgave eller symptom | Dokument | Status |
| --- | --- | --- | --- |
| Helm | Render og validér chart uden install | [Render og validér Jenkins-chartet](../howto/render-og-valider-jenkins-chart.md) | Verificeret |
| Credentials | Opret admin-secret | [Opret Jenkins admin-secret](../howto/opret-jenkins-admin-secret.md) | Historisk verificeret; skal gentages |
| Installation | Installér eller opdatér Jenkins | [Installér eller opdatér Jenkins](../howto/installer-eller-opdater-jenkins.md) | Historisk verificeret; skal gentages |
| Adgang | Log ind gennem ingress eller port-forward | [Log ind på Jenkins](../howto/log-ind-paa-jenkins.md) | Historisk verificeret; skal gentages |
| JCasC | Bekræft konfiguration fra git | [Verificér JCasC](../howto/verificer-jcasc.md) | Forberedt |
| Genopbygning | Genskab eller rul Jenkins tilbage | [Genopbyg eller rul Jenkins tilbage](../howto/genopbyg-eller-rul-jenkins-tilbage.md) | Forberedt |
| Symptom | Helm-releasen fejler eller hænger | [Helm-release fejler](../runbooks/helm-release-fejler.md) | Forberedt |
| Symptom | PVC forbliver `Pending` | [PVC Pending](../runbooks/jenkins-pvc-pending.md) | Forberedt |
| Symptom | Jenkins pod er ikke stabil | [Jenkins CrashLoopBackOff](../runbooks/jenkins-crashloopbackoff.md) | Forberedt |
| Symptom | JCasC reload fejler | [JCasC reload fejler](../runbooks/jcasc-reload-fejler.md) | Forberedt |
| Symptom | Jenkins-siden er utilgængelig | [Ingress giver fejl eller timeout](../runbooks/jenkins-ingress-utilgaengelig.md) | Forberedt |
| Symptom | Login afvises | [Jenkins-login fejler](../runbooks/jenkins-login-fejler.md) | Forberedt |

## Næste dækningsrunde

Når Fase 2–3 begynder, skal tabellen udvides med pipelines, shared libraries,
agent-pods, image-builds, registry og kvalitetsgate. De runbooks, der nu er
markeret som forberedt, skal opdateres med faktisk kørselsbevis, når scenariet
første gang afprøves.
