# Summary

[Introduktion](index.md)

# Lærebog

- [Læringssti](laerebog/index.md)
  - [Fase 0 – Miljø, git og grundlag](laerebog/fase-0/index.md)
    - [Trin 1 – Forbered repo og værktøjer](laerebog/fase-0/01-forbered-repo-og-vaerktoejer.md)
    - [Trin 2 – Bootstrap k3s](laerebog/fase-0/02-bootstrap-k3s.md)
    - [Trin 3 – Verificér klynge og kubeconfig](laerebog/fase-0/03-verificer-klynge-og-kubeconfig.md)
    - [Trin 4 – Gem bevis](laerebog/fase-0/04-gem-bevis.md)
    - [Trin 5 – Rollback med dry-run](laerebog/fase-0/05-rollback-dry-run.md)
    - [Trin 6 – Forståelse og luk fasen](laerebog/fase-0/06-forstaaelse-og-luk-fasen.md)
  - [Fase 1 – Jenkins på k3s med JCasC](laerebog/fase-1/index.md)
    - [Trin 1 – Validér chartet](laerebog/fase-1/01-render-helm-chart.md)
    - [Trin 2 – Opret admin-secret](laerebog/fase-1/02-opret-admin-secret.md)
    - [Trin 3 – Installér Jenkins](laerebog/fase-1/03-installer-jenkins.md)
    - [Trin 4 – Verificér podden](laerebog/fase-1/04-verificer-pod.md)
    - [Trin 5 – Log ind](laerebog/fase-1/05-log-ind.md)
    - [Trin 6 – Verificér JCasC](laerebog/fase-1/06-verificer-jcasc.md)
    - [Trin 7 – Genopbyg fra git](laerebog/fase-1/07-genopbyg-fra-git.md)
    - [Trin 8 – Luk fasen](laerebog/fase-1/08-luk-fasen.md)

# Teori

- [Teorioversigt](teori/index.md)
- [Kubernetes, k3s og runtime](teori/kubernetes-k3s-og-runtime.md)
- [Containerd og Docker](teori/containerd-og-docker.md)
- [Kubeconfig](teori/kubeconfig.md)
- [k3s og k3d](teori/k3s-og-k3d.md)
- [Jenkins-arkitektur og inputfiler](teori/jenkins-arkitektur-og-inputfiler.md)
- [Helm-chart og release](teori/helm-chart-og-release.md)
- [JCasC, credentials og sikkerhedsrealm](teori/jcasc-credentials-og-sikkerhed.md)
- [StatefulSet, PVC og ingress](teori/statefulset-pvc-og-ingress.md)
- [Bevis og genopbygning fra git](teori/bevis-og-genopbygning.md)

# How-to

- [How-to-oversigt](howto/index.md)
- [Bootstrap laboratoriemiljøet](howto/bootstrap-laboratoriemiljoet.md)
- [Indsaml kørselsbevis](howto/indsaml-bevis.md)
- [Rul k3s-laboratoriet tilbage](howto/rul-k3s-laboratoriet-tilbage.md)
- [Inspicér container-runtime](howto/inspicer-container-runtime.md)
- [Håndter flere kubeconfigs](howto/haandter-flere-kubeconfigs.md)
- [Opret en lokal k3d-testklynge](howto/opret-lokal-k3d-testklynge.md)
- [Inspicér k3s på hosten](howto/inspicer-k3s-paa-hosten.md)
- [Render og validér Jenkins-chartet](howto/render-og-valider-jenkins-chart.md)
- [Opret Jenkins admin-secret](howto/opret-jenkins-admin-secret.md)
- [Installér eller opdatér Jenkins](howto/installer-eller-opdater-jenkins.md)
- [Log ind på Jenkins](howto/log-ind-paa-jenkins.md)
- [Verificér JCasC](howto/verificer-jcasc.md)
- [Genopbyg eller rul Jenkins tilbage](howto/genopbyg-eller-rul-jenkins-tilbage.md)
- [Check dokumentationen](howto/check-dokumentationen.md)

# Runbooks

- [Runbookoversigt](runbooks/index.md)
- [Node NotReady](runbooks/node-notready.md)
- [Kubernetes-API utilgængeligt](runbooks/kubernetes-api-utilgaengeligt.md)
- [ImagePullBackOff](runbooks/imagepullbackoff.md)
- [docker ps viser ikke klyngens containere](runbooks/docker-ps-virker-ikke-paa-k3s.md)
- [Kubeconfig overskriver eller giver uventet adgang](runbooks/kubeconfig-overskriver-eller-giver-uventet-adgang.md)
- [k3d kan ikke starte](runbooks/k3d-kan-ikke-starte.md)
- [k3d-data forsvinder efter sletning](runbooks/k3d-data-forsvinder-efter-sletning.md)
- [Port 80 eller 443 er optaget](runbooks/port-80-eller-443-optaget.md)
- [Helm-release fejler](runbooks/helm-release-fejler.md)
- [Jenkins PVC Pending](runbooks/jenkins-pvc-pending.md)
- [Jenkins CrashLoopBackOff](runbooks/jenkins-crashloopbackoff.md)
- [JCasC reload fejler](runbooks/jcasc-reload-fejler.md)
- [Jenkins ingress utilgængelig](runbooks/jenkins-ingress-utilgaengelig.md)
- [Jenkins-login fejler](runbooks/jenkins-login-fejler.md)

# Reference

- [Referenceoversigt](reference/index.md)
- [Versioner og images](reference/versioner-og-images.md)
- [Namespaces og endepunkter](reference/namespaces-og-endepunkter.md)
- [Jenkins-konfiguration](reference/jenkins-konfiguration.md)
- [Filer, stier og kommandoer](reference/filer-stier-og-kommandoer.md)
- [Dokumentationsdækning](reference/dokumentationsdaekning.md)
- [Dokumentationskontrol](reference/dokumentationskontrol.md)

# Projekt

- [Arkitektur](arkitektur.md)
- [Beslutninger](beslutninger/index.md)
  - [ADR 0001 – mdBook-dokumentation](beslutninger/0001-mdbook-dokumentationsmodel.md)
  - [ADR 0002 – k3s på hosten](beslutninger/0002-k3s-direkte-paa-hosten.md)
  - [ADR 0003 – Helm og JCasC adskilt](beslutninger/0003-helm-og-jcasc-adskilt.md)
  - [ADR 0004 – pinned chart og images](beslutninger/0004-pin-chart-og-images.md)
- [Logbog](historik/logbog.md)
