# Beslutninger

Architecture Decision Records (ADR'er) dokumenterer varige valg, alternativer,
konsekvenser og hvornår et valg skal tages op igen.

## Indeks

| ADR | Beslutning | Status |
| --- | --- | --- |
| [0001](0001-mdbook-dokumentationsmodel.md) | mdBook som samlet lærings- og driftsdokumentation | Vedtaget |
| [0002](0002-k3s-direkte-paa-hosten.md) | k3s direkte på hosten frem for k3d | Vedtaget |
| [0003](0003-helm-og-jcasc-adskilt.md) | Helm deployment-lag og JCasC konfigurationslag adskilt | Vedtaget |
| [0004](0004-pin-chart-og-images.md) | Chart, controller- og agent-images pinnes | Vedtaget |

## Skabelon

Nye ADR’er følger denne rækkefølge:

```markdown
# ADR NNNN: Titel

**Status:** Foreslået / Vedtaget / Erstattet

## Kontekst
## Beslutning
## Alternativer
## Konsekvenser
## Verifikation
## Hvornår skal beslutningen tages op igen?
## Relaterede dokumenter
```

En ADR skal forklare, hvorfor et valg blev truffet. Den skal ikke duplikere en
teoretisk forklaring eller en how-to.
