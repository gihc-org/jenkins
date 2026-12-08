# Dokumentationskontrol

**Verificeret:** 2026-12-08 lokalt. GitHub Actions-workflowen er ikke kørt på
GitHub endnu.

## Lokal kommando

```bash
./scripts/check-docs.sh
```

## Trin

1. Scriptet kontrollerer, at `mdbook` og `python3` findes.
2. `mdbook build` genererer bogen i `book/`.
3. `scripts/check_docs_links.py` kontrollerer lokale Markdown-links.
4. Linkcheckeren kontrollerer links og anchors i genereret HTML.
5. En fejl giver exitkode 1.

`book/404.html` og `book/print.html` springes over som mdBooks genererede
særlayouts, fordi deres links ikke har samme relative kontekst som de øvrige
kapitler.

## CI

Workflowen `.github/workflows/docs.yml`:

- kører ved push til `trunk`, pull requests og manuel start;
- kræver `contents: read`;
- installerer `mdbook` `0.5.4`;
- kører `./scripts/check-docs.sh`;
- uploader den genererede bog som et workflow-artifact.

Workflowen har ingen adgang til klyngen, kubeconfig eller secrets.

## Verifikation

- [Positiv lokal kørsel](../bevis/fase-0/docs-ci-validation-2026-12-08.txt)
- [Workflow](https://github.com/gihc-org/jenkins/blob/trunk/.github/workflows/docs.yml)
- [Lokal kontrolkommando](../../scripts/check-docs.sh)
