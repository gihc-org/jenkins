# Trin 2 – Opret admin-secret'en

Tilbage til [Fase 1](index.md).

**Status:** Gennemført på den oprindelige maskine 2026-10-13. Secret'en findes
ikke på erstatningsmaskinen og skal genskabes her.

## Gør

```bash
kubectl create secret generic jenkins-admin -n jenkins \
  --from-literal=jenkins-admin-user=admin \
  --from-literal=jenkins-admin-password="$(openssl rand -base64 18)"
```

## Forventet

`secret/jenkins-admin created`.

## Hvorfor

Chartet henter admin-brugeren fra denne secret
(`controller.admin.existingSecret` i `helm-values.yaml`), så passwordet aldrig
står i git. Det er samme mønster som opslagets sikkerhedskrav. Læs mere om
[JCasC, credentials og sikkerhedsrealm](../../teori/jcasc-credentials-og-sikkerhed.md#credentials-ud-af-git).

## Skriv

Notér i `docs/historik/logbog.md` at secret'en er oprettet — men **ikke** passwordet. Hent
det frem sådan, når du skal logge ind:

```bash
kubectl get secret jenkins-admin -n jenkins \
  -o jsonpath='{.data.jenkins-admin-password}' | base64 -d; echo
```

Chartets egen NOTES foreslår en anden vej til samme værdi — den læser filen inde
i podden, som er den Secret, du netop projicerede ind. Værdien er den samme;
fordelen ved den første er, at den også virker, når Jenkins ikke kører:

```bash
kubectl exec -n jenkins svc/jenkins -c jenkins -- \
  /bin/cat /run/secrets/additional/chart-admin-password; echo
```

Vil du have et bevis for *at* secret'en findes, uden at trække værdien ud i
terminalen, viser denne kun nøglenavnene:

```bash
kubectl get secret jenkins-admin -n jenkins \
  -o go-template='{{range $k,$v := .data}}{{$k}}{{"\n"}}{{end}}'
```

**Hvad dette skridt ikke løser:** værdien ligger base64-kodet i k3s' datastore —
kodning, ikke kryptering, og `--secrets-encryption` er ikke slået til som
standard. Den er statisk, der er ingen revisionslog over hvem der læste den, og
oprettelsen er en manuel kommando, altså ikke noget git kan genskabe.

Konsekvensen dukker op i **trin 7**: `rollback.sh --delete-data` sletter
namespacet og dermed også Secret'en, så en genopbygning kræver, at dette skridt
køres igen — med et *nyt* password. "Miljøet kan genopbygges fra git" er derfor
sandt for alt undtagen credentials, og det er præcis den afgrænsning **fase 6**
(Vault) lukker: Vault som kilde med audit-log, og en `ExternalSecret` i git der
genskaber Secret'en efter en wipe, uden at chartet eller `existingSecret` ændrer
sig. Mønstret i fuld længde står i `docs/arkitektur.md` under
"Secrets: nu og i produktion".

## Relateret

- [How-to: Opret Jenkins admin-secret](../../howto/opret-jenkins-admin-secret.md)
- [JCasC, credentials og sikkerhedsrealm](../../teori/jcasc-credentials-og-sikkerhed.md)
- [Forrige trin](01-render-helm-chart.md)
- [Næste trin](03-installer-jenkins.md)
