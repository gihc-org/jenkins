# Trin 8 – Luk fasen

Tilbage til [Fase 1](index.md).

**Status:** Ikke gennemført på erstatningsmaskinen.

## Gør

1. Svar kort på forståelsesspørgsmålene nedenfor med egne ord, og læg den
   uddybende viden i `docs/teori/` eller relevante runbooks.
2. Skriv en linje i `docs/historik/logbog.md` om hvad der blev gjort og hvorfor.
3. Sæt status i `PLAN.md` for Fase 1 til `færdig`.
4. Commit: `git commit -m "fase 1: Jenkins kører med JCasC fra git"`

## Hvorfor

Fasen er ikke dokumenteret, fordi den virker — den er dokumenteret, når nogen kan
læse bagefter hvad der blev gjort, hvorfor, og hvordan det blev bevist. Læs mere
om [bevis og genopbygning fra git](../../teori/bevis-og-genopbygning.md#luk-fasen).

## Forståelsesspørgsmål

Svar herunder, med egne ord, uden at slå op først.

1. Hvilke dele af Jenkins kan JCasC konfigurere, og hvilke kan det ikke?
   >
2. Hvad sker der ved opstart, hvis JCasC-YAML'en er ugyldig?
   >
3. Hvordan fandt vi plugin-konflikten i trin 1, og hvorfor havde det været
   sværere at finde uden `helm template`?
   >
4. Hvorfor har controlleren `numExecutors: 0`?
   >
5. Hvorfor står admin-password i en Secret og ikke i `helm-values.yaml`?
   >
6. Hvad betyder det, at vi bevidst *ikke* sætter `numExecutors` og
   `securityRealm` i `jenkins.yaml`?
   >

## Læs om det

- JCasC-plugin: <https://plugins.jenkins.io/configuration-as-code/>
- JCasC-dokumentation og demoer:
  <https://github.com/jenkinsci/configuration-as-code-plugin>
- JCasC-eksempler — den mappe chartets NOTES peger på:
  <https://github.com/jenkinsci/configuration-as-code-plugin/tree/master/demos>
- Jenkins-sikkerhed, hvor security realm og authorization strategy er forklaret:
  <https://www.jenkins.io/doc/book/security/>
- **På din egen kørende Jenkins:**
  `https://jenkins.lab.local/configuration-as-code/reference` viser *alle*
  felter, netop din version understøtter. Det er den autoritative opslagsbog, når
  du skal skrive JCasC.
- Jenkins Helm chart: <https://github.com/jenkinsci/helm-charts>
- Kubernetes-plugin (agent-pods): <https://plugins.jenkins.io/kubernetes/>

## Relateret

- [Forrige trin](07-genopbyg-fra-git.md)
