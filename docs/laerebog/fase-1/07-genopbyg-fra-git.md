# Trin 7 – Bevis: genopstå fra git alene

Tilbage til [Fase 1](index.md).

**Status:** Ikke gennemført på erstatningsmaskinen.

## Gør

```bash
./lab/jenkins/rollback.sh --delete-data      # fjerner release OG Jenkins-hjem
helm upgrade --install jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'
kubectl get pods -n jenkins -w
```

## Forventet

Jenkins kommer op igen med samme konfiguration. Da Jenkins-hjemmet blev slettet,
er der ingen jobs tilbage — det, der kommer op, kommer udelukkende fra git.

## Hvorfor

Det er selve definitionen på JCasC. Kan systemet genopstå uden menneskelige
indgreb i UI'et, er konfigurationen virkelig kode. Samtidig afprøver du fasens
rollback, som Definition of Done kræver. Læs mere om
[bevis og genopbygning fra git](../../teori/bevis-og-genopbygning.md#genopstå-fra-git-alene).

## Skriv

Notér resultatet i logbogen.

## Relateret

- [How-to: Genopbyg eller rul Jenkins tilbage](../../howto/genopbyg-eller-rul-jenkins-tilbage.md)
- [Forrige trin](06-verificer-jcasc.md)
- [Næste trin](08-luk-fasen.md)
