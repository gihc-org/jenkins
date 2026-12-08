# Fase 1 – Jenkins på k3s med JCasC

Tilbage til [Læringsstien](../index.md).

**Målet med fasen:** Jenkins kører i klyngen, og hele dets konfiguration kommer
fra git via JCasC. Når fasen er slut, kan vi slette deploymentet og bygge det op
igen fra git alene — uden at klikke i UI'et.

> **Maskinskifte:** Trin 1–5 blev gennemført på den oprindelige laptop. Den
> aktuelle maskine har klynge og kubeconfig, men hverken admin-secret, PVC eller
> Jenkins-release. [Fase 0](../fase-0/index.md) er lukket, og trin 1 er
> valideret igen her. Trin 2–5 skal gentages, før trin 6 forsøges. De øvrige
> gamle beviser dokumenterer stadig den oprindelige maskine.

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

## Teori

- [Jenkins-arkitektur og inputfiler](../../teori/jenkins-arkitektur-og-inputfiler.md)
- [Helm-chart og release](../../teori/helm-chart-og-release.md)
- [JCasC, credentials og sikkerhedsrealm](../../teori/jcasc-credentials-og-sikkerhed.md)
- [StatefulSet, PVC og ingress](../../teori/statefulset-pvc-og-ingress.md)
- [Bevis og genopbygning fra git](../../teori/bevis-og-genopbygning.md)

## Trin

| Trin | Handling | Status |
| --- | --- | --- |
| [1](01-render-helm-chart.md) | Validér chartet med `helm template` | Gennemført på ny maskine 2026-12-05 |
| [2](02-opret-admin-secret.md) | Opret admin-secret uden for git | Skal gentages på ny maskine |
| [3](03-installer-jenkins.md) | Installér eller opdatér Jenkins-releasen | Skal gentages på ny maskine |
| [4](04-verificer-pod.md) | Følg StatefulSet-podden til `Running` | Skal gentages på ny maskine |
| [5](05-log-ind.md) | Log ind gennem ingress eller port-forward | Skal gentages på ny maskine |
| [6](06-verificer-jcasc.md) | Bekræft systembeskeden fra JCasC-filen | Ikke gennemført |
| [7](07-genopbyg-fra-git.md) | Genopbyg fra git efter kontrolleret rollback | Ikke gennemført |
| [8](08-luk-fasen.md) | Besvar spørgsmål, dokumentér og luk fasen | Ikke gennemført |

## Bevis

Beviser lægges i [`docs/bevis/fase-1/`](../../bevis/fase-1/rendered.yaml).
Gamle beviser fra den oprindelige maskine er historiske og skal genskabes på
erstatningsmaskinen.

## Fasen er færdig når

- trin 1–8 er gennemført og har kørselsbevis;
- forståelsesspørgsmålene i [trin 8](08-luk-fasen.md) er besvaret med egne ord;
- den uddybende viden er placeret i relevante referencer;
- Jenkins kan genopbygges fra git efter den kontrollerede rollback;
- `PLAN.md` og logbogen er opdateret, og ændringerne er committet.
