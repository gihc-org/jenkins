# Render og validér Jenkins-chartet

**Mål:** Kontrollere chart, values og JCasC-input uden at installere noget i
klyngen.

**Forudsætninger:** Helm-repoet `jenkins/jenkins` er tilgængeligt, og chart
`5.9.68` findes lokalt eller kan hentes.

## Gør

```bash
helm template jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml' \
  > docs/bevis/fase-1/rendered.yaml
```

## Forventet

Kommandoen slutter uden fejl og skriver cirka 700 linjer YAML.

## Kontrollér

```bash
grep -n '^kind:' docs/bevis/fase-1/rendered.yaml
grep -n 'host: ' docs/bevis/fase-1/rendered.yaml
grep -n 'image:.*2.580.1-jdk21' docs/bevis/fase-1/rendered.yaml
```

Kontrollér mindst image-tag, ingress-host, `local-path` og ressourcegrænser.

## Begrænsning

`helm template` validerer ikke mod API-serveren. Et image eller en version, der
ikke findes, viser sig først ved installation eller opstart.

## Lærebog

- [Fase 1, trin 1 – Validér chartet](../laerebog/fase-1/01-render-helm-chart.md)
- [Helm-chart og release](../teori/helm-chart-og-release.md)
