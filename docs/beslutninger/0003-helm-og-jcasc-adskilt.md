# ADR 0003: Helm deployment-lag og JCasC konfigurationslag adskilt

**Status:** Vedtaget 2026-10-11

**Fase:** Fase 1 – Jenkins på k3s med JCasC

## Kontekst

Jenkins-controlleren skal kunne genopbygges fra git uden manuelle ændringer i
UI'et. Deployment og Jenkins' interne konfiguration ændrer sig af forskellige
årsager og bør derfor have hver sin review- og versionsflade.

## Beslutning

- `jenkins/helm-values.yaml` beskriver deployment: image, ressourcer,
  persistence, ingress, serviceaccounts, RBAC og plugins.
- `jenkins/casc/jenkins.yaml` beskriver Jenkins' interne konfiguration gennem
  JCasC, herunder systembesked og Kubernetes-cloud.
- Helm-chartet modtager JCasC-filen gennem `--set-file` og pakker den i en
  ConfigMap.

Chartets `defaultConfig` bevarer de generiske standardindstillinger, mens
laboratoriets JCasC kun tilføjer egne indstillinger. Felter, som chartet allerede
ejer, gentages ikke i `jenkins.yaml`.

## Alternativer

- **Al konfiguration i Helm values:** Gør values-filen stor og blander
  deployment med Jenkins-domænekonfiguration.
- **UI-konfiguration:** Kan ikke genopbygges reproducerbart og behandles som
  drift.

## Konsekvenser

- Der er to tydelige inputfiler med hver sit reviewfokus.
- Helm-renderet kan kontrolleres uden en klynge.
- Ændringer i JCasC kan genindlæses gennem `config-reload`-sidecar'en.
- Secrets refereres ved navn og ligger ikke i nogen af filerne.

## Verifikation

- [Jenkins-arkitektur og inputfiler](../teori/jenkins-arkitektur-og-inputfiler.md)
- [JCasC, credentials og sikkerhedsrealm](../teori/jcasc-credentials-og-sikkerhed.md)
- [Renderet Jenkins-manifest](../bevis/fase-1/rendered.yaml)

## Hvornår skal beslutningen tages op igen?

Hvis chartets konfigurationsmekanisme ændres væsentligt, eller hvis flere
Jenkins-instanser skal have fælles og lokale konfigurationslag.
