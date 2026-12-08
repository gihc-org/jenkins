# Fase 1 – Jenkins på k3s med JCasC

Fase 1 forbinder Jenkins-konfigurationen i git med en kørende controller i
k3s. Målet er et Jenkins-miljø, som kan genopbygges fra git uden manuelle klik
i UI'et.

> **Migreringsstatus:** Dette er en ny faseindgang. Det fulde, nuværende faseark
> ligger fortsat i [faser/fase-1.md](../../faser/fase-1.md) og er den kanoniske
> arbejdsinstruktion, indtil trinnene er opdelt.

Fasen er midlertidigt sat på pause under dokumentationsmigreringen. Aktuel
status og næste faglige handling står i `PLAN.md` og `TODO.md`.

## Læringsmål

Efter fasen kan du:

- forklare forskellen mellem Helm-chart, values og en installeret release;
- kontrollere et chart med `helm template`, før det rammer klyngen;
- forklare hvorfor Jenkins kører som StatefulSet med en PVC;
- oprette og referere en Secret uden at credentialen ligger i git;
- følge Jenkins-opstart gennem init-containere, controller og config-reload;
- verificere at JCasC-konfigurationen kommer fra git;
- genopbygge Jenkins fra git og udføre fasens rollback kontrolleret.

## Forudsætninger

- Fase 0 er gennemført, og klyngen er `Ready`
- Helm-repoet med Jenkins-chartet er tilgængeligt
- `jenkins/helm-values.yaml` og `jenkins/casc/jenkins.yaml` er tilgængelige
- der er tilstrækkelig CPU, RAM og diskplads til controlleren

## Trinoversigt

1. Validér chartet med `helm template`.
2. Opret admin-secret uden for git.
3. Installér eller opdatér Jenkins-releasen.
4. Følg StatefulSet-podden til `Running`.
5. Log ind gennem ingress eller port-forward.
6. Bekræft systembeskeden fra JCasC-filen.
7. Genopbyg fra git alene efter kontrolleret rollback.
8. Besvar forståelsesspørgsmål, dokumentér og luk fasen.

Trinnene ovenfor er kun et overblik. Kommandoer, forventet output og
beviskrav står i det fulde faseark.

## Bevis

Beviser lægges i [`docs/bevis/fase-1/`](../../bevis/fase-1/). Gamle beviser fra
den oprindelige maskine er historiske og skal genskabes på erstatningsmaskinen.

## Gå til den fulde instruktion

- [Fase 1 – Jenkins på k3s med JCasC](../../faser/fase-1.md)
- [Arkitektur](../../arkitektur.md)
- [Beslutningen om mdBook-dokumentation](../../beslutninger/0001-mdbook-dokumentationsmodel.md)
