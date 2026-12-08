# Check dokumentationen

**Mål:** Bygge mdBook og kontrollere alle lokale links med samme kommando som
CI.

## Gør

Fra repositoryets rod:

```bash
./scripts/check-docs.sh
```

Scriptet kræver `mdbook` `0.5.4` og `python3`. Det bygger `book/`, kontrollerer
Markdown-kilder og validerer genererede HTML-links og anchors.

## Forventet

```text
Building documentation with mdbook v0.5.4
...
Markdown source links: ...
Generated HTML links: ...
Documentation checks passed.
```

Et manglende fil- eller anchor-link giver exitkode 1 og en sti til fejlen.

## Automatisk kontrol

GitHub Actions-workflowen
[`docs.yml`](https://github.com/gihc-org/jenkins/blob/trunk/.github/workflows/docs.yml)
kører samme script ved push til `trunk`, pull requests og manuelle kørsler.

## Relateret

- [Dokumentationskontrol](../reference/dokumentationskontrol.md)
- [ADR 0001 – mdBook-dokumentation](../beslutninger/0001-mdbook-dokumentationsmodel.md)
