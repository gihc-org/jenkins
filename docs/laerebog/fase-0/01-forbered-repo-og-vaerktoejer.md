# Trin 1 – Forbered repo og værktøjer

Tilbage til [Fase 0](index.md).

**Status:** Gennemført på erstatningsmaskinen 2026-12-04.

## Gør

Kontrollér de værktøjer, som bootstrap og Fase 1 kræver:

```bash
command -v curl openssl git kubectl
kubectl version --client
git status
```

Mangler `kubectl`, følges
[installationsvejledningen i repositoryets README](https://github.com/gihc-org/jenkins#installér-kubectl-på-debian-x86_64).

## Forventet

- `curl`, `openssl`, `git` og `kubectl` findes.
- `git status` viser den forventede branch og et kendt arbejdstræ.
- `kubectl version --client` viser den installerede klientversion.

## Hvorfor

Scriptet må ikke begynde at installere k3s og Helm, hvis det mangler værktøjer
til at verificere resultatet. Git-historikken og den lokale klon skal også være
på plads, før miljøet ændres.

## Skriv

Værktøjsversionerne indgår i `docs/bevis/fase-0/tool-versions.txt`, og
git-grundlaget dokumenteres i `docs/bevis/fase-0/git-log.txt`.

## Relateret

- [Næste trin](02-bootstrap-k3s.md)
