# ADR 0004: Chart, controller- og agent-images pinnes

**Status:** Vedtaget 2026-10-11

**Fase:** Fase 1 – Jenkins på k3s med JCasC

## Kontekst

En Helm-reference som `jenkins/jenkins` og tags som `lts-jdk21` følger det
nyeste i et lokalt repoindeks eller på et image-registry. Samme kommando kan
derfor give forskellige resultater over tid og på forskellige maskiner.

## Beslutning

Laboratoriet bruger:

- chart `jenkins/jenkins` version `5.9.68`;
- controller-image `docker.io/jenkins/jenkins:2.580.1-jdk21`;
- agent-image `jenkins/inbound-agent:3385.vf1123fb_515da_-1-jdk21`.

Chartets fire egne plugins følger chartversionen. Øvrige plugins er stadig en
flydende akse og skal pinnes i Fase 2.

## Alternativer

- **Flydende `lts`- og `latest`-tags:** Nemmere ved første opsætning, men giver
  ikke et reproducerbart laboratorium.
- **Kun chartversion:** Binder chartets defaults, men ikke nødvendigvis alle
  images og runtimevalg.

## Konsekvenser

- Et versionsløft er en bevidst opgave med nyt render, filtreret diff,
  installation og logbogsføring.
- `pullPolicy: IfNotPresent` er kun en optimering med en fast tag; den kan ikke
  alene garantere en bestemt version.
- Plugins skal fortsat pinnes, før hele miljøet er fuldt reproducerbart.

## Verifikation

- [Helm-chart og release](../teori/helm-chart-og-release.md)
- [Rendered Jenkins-manifest](../bevis/fase-1/rendered.yaml)
- [Reference: versioner og images](../reference/versioner-og-images.md)

## Hvornår skal beslutningen tages op igen?

Ved et bevidst versionsløft, ændret Jenkins LTS-linje eller når plugin-listen
gøres fuldt reproducerbar i Fase 2.
