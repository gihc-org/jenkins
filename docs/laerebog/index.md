# Lærebogen

Lærebogen følger laboratoriets faseinddelte forløb. Faserne bygger kompetencer
oven på hinanden: først et stabilt k3s-miljø, derefter Jenkins med JCasC,
pipelines, agenter, integrationer, kvalitet, secrets og drift.

## Sådan bruges bogen

- Læs faserne i rækkefølge første gang.
- Arbejd ét trin ad gangen.
- Behandl **Gør / Forventet / Hvorfor / Skriv** som fire forskellige dele.
- Betragt kørslen og dens output som bevis; konfigurationsfiler er input.
- Brug det aktuelle faseark som arbejdsprocedure, indtil how-to- og
  runbook-kapitlerne er udtrukket.

Den løbende status og næste handling findes i repositoryets `PLAN.md` og
`TODO.md`. Lærebogen beskriver forløbet; den er ikke den operationelle
statuskilde.

## Faser

| Fase | Emne | Læringsfokus |
| --- | --- | --- |
| [Fase 0](fase-0/index.md) | Miljø, git og grundlag | k3s, kubeconfig, namespaces og kørselsbevis |
| [Fase 1](fase-1/index.md) | Jenkins på k3s med JCasC | Helm, StatefulSet, PVC, Secret, ingress og JCasC |

Senere faser oprettes, når arbejdet når dem. Det holder lærebogen foran
laboratoriet og undgår detaljerede instruktioner, som endnu ikke er afprøvet.

## Faseindgangene

En faseindgang beskriver læringsmål, forudsætninger og sammenhængen mellem
trinnene. Under migreringen har Fase 1 egne trinsider, mens Fase 0 fortsat
linker til det eksisterende faseark med den fulde arbejdsinstruktion.

Efter opdelingen vil hvert trin få sin egen side. Teorien flyttes til
`docs/teori/`, mens konkrete genbrugelige opgaver og symptomer flyttes til
`docs/howto/` og `docs/runbooks/`.
