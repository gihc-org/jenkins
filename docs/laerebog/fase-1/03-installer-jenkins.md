# Trin 3 – Installér Jenkins

Tilbage til [Fase 1](index.md).

**Status:** Gennemført på den oprindelige maskine 2026-10-13. Jenkins-releasen
findes ikke på erstatningsmaskinen og skal oprettes her.

## Gør

```bash
helm upgrade --install jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'
```

## Forventet

`STATUS: deployed`. `REVISION` er 1 første gang — og højere, hvis der lå en
release i forvejen, for `upgrade --install` opdaterer hellere end at fejle. Fik
du `REVISION: 2`, er det altså ikke en fejl, men et tidligere forsøg:
`helm history jenkins -n jenkins` viser begge revisioner med chart-version.

## Hvorfor

`upgrade --install` betyder "opret hvis den ikke findes, opdater hvis den gør" —
samme kommando kan køres igen og igen. Det er derfor, konfigurationen kan leve i
git. Læs mere om
[Helm-chart og release](../../teori/helm-chart-og-release.md#helm-upgrade---install-nu-rammer-det-klyngen).

## Skriv

```bash
helm status jenkins -n jenkins > docs/bevis/fase-1/helm-install.txt
```

Kørt 2026-10-13 med `REVISION: 2`; outputtet ligger i
`docs/bevis/fase-1/helm-install.txt`. `helm status jenkins -n jenkins` kan
supplere filen med den kanoniske status-visning.

## Relateret

- [How-to: Installér eller opdatér Jenkins](../../howto/installer-eller-opdater-jenkins.md)
- [Helm-chart og release](../../teori/helm-chart-og-release.md)
- [Forrige trin](02-opret-admin-secret.md)
- [Næste trin](04-verificer-pod.md)
