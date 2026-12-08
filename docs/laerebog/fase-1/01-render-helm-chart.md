# Trin 1 – Validér konfigurationen uden en klynge

Tilbage til [Fase 1](index.md).

**Status:** Gennemført på den oprindelige maskine 2026-10-07 og genskabt på
erstatningsmaskinen 2026-12-05.

## Gør

```bash
helm template jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml' \
  > docs/bevis/fase-1/rendered.yaml
```

## Forventet

Ingen fejl, og en fil med ~700 linjer YAML.

## Hvorfor

`helm template` er en tør kørsel. Den fanger fejl i values, før noget rammer
klyngen — fx plugin-konflikten, vi fandt her. Læs mere om
[Helm-chart og release](../../teori/helm-chart-og-release.md#helm-template-oversæt-uden-at-installere).

## Skriv

`docs/bevis/fase-1/rendered.yaml`. Filen blev oprindeligt renderet 2026-10-07
med 706 linjer og igen 2026-10-11 med de pinnede tags. På erstatningsmaskinen
blev den genskabt 2026-12-05 med 710 linjer uden fejl. Efter filtrering af
Helm-testpoddens tilfældige navn var der ingen forskel fra det tidligere render.

## Relateret

- [How-to: Render og validér Jenkins-chartet](../../howto/render-og-valider-jenkins-chart.md)
- [Helm-chart og release](../../teori/helm-chart-og-release.md)
- [Bevis og genopbygning fra git](../../teori/bevis-og-genopbygning.md)
- [Næste trin](02-opret-admin-secret.md)
