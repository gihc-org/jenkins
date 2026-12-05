# Referencer

Denne mappe er laboratoriets opslagsværk. Her samles varig viden om
komponenterne, deres samspil, beslutningerne bag opsætningen og de vigtigste
fælder. Indholdet er ordnet efter emne, ikke efter den fase hvor det først blev
lært.

## Sådan bruges referencerne

- **Fasearket** beskriver den konkrete arbejdsgang og peger på relevante
  referencer og beviser.
- **Referencen** forklarer begrebet på tværs af faser: hvordan det virker,
  hvorfor det er valgt, hvordan det fejlsøges, og hvornår svaret kan ændre sig.
- **Beviset** er det rå output fra en faktisk kørsel.
- **Runbooken** er handlingslisten, når et bestemt symptom opstår under drift.

En oplysning skal have ét kanonisk hjem. Fasearket må gerne gentage nok til at
være læsbart, men den uddybende forklaring skal ligge i referencen og linkes.

## Indeks

| Emne | Dækker | Fase | Verificeret |
| --- | --- | --- | --- |
| [Containerd og Docker](containerd-og-docker.md) | Runtime-lag, CRI, image-store og fejlfinding på k3s | 0 | 2026-12-05 |
| [Kubeconfig](kubeconfig.md) | Clusters, users, contexts, adgang og Jenkins' brug af credentials | 0 | 2026-12-05 |
| [k3s og k3d](k3s-og-k3d.md) | Valget af host-installeret k3s på den nuværende maskine | 0 | 2026-12-05 |

### Planlagte emner

Disse emner er synlige i Fase 1-arket og oprettes, når arbejdet når dem. De
oprettes ikke som tomme filer på forhånd.

| Emne | Udgangspunkt |
| --- | --- |
| Helm chart, template og release | Trin 1 og 3 |
| StatefulSet, PVC og `local-path` | Trin 4 |
| JCasC-opstart og config-reload | Trin 4 og 6 |
| Secret, security realm og authorization | Trin 2 og 5 |
| Ingress og port-forward | Trin 5 |
| Jenkins Kubernetes-cloud og agent-pods | Teorien og senere Fase 3 |

## Skabelon

Nye referencer følger denne rækkefølge:

```markdown
# Emne

**Kort svar:** ...

**Verificeret:** YYYY-MM-DD · relevante versioner

## Sådan hænger det sammen
## I dette laboratorium
## Symptomer og fælder
## Kommandoer
## Verifikation og kilder
## Relaterede dokumenter
```

Kort svar står først, så dokumentet kan bruges midt i en fejlsøgning.
Versionsafhængige detaljer skal markeres som sådan. Et afsnit om, hvornår
beslutningen eller svaret ville ændre sig, er især vigtigt ved arkitekturvalg.
