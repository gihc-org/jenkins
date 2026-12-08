# Trin 5 – Log ind i UI'et

Tilbage til [Fase 1](index.md).

**Status:** Gennemført på den oprindelige maskine 2026-10-14. Skal gentages på
erstatningsmaskinen efter Secret og release er genskabt.

## Gør

Hent passwordet med kommandoen fra [trin 2](02-opret-admin-secret.md), og åbn
<http://jenkins.lab.local> i browseren. Log ind med `admin` og passwordet.

Virker `lab.local` ikke (fx hvis `/etc/hosts` mangler posterne), så brug
port-forwarding i stedet:

```bash
kubectl port-forward -n jenkins svc/jenkins 8080:8080
# åbn derefter http://localhost:8080
```

## Forventet

Jenkins' forside.

## Udfald

Logget ind med `admin` og passwordet fra trin 2. Det er den første
ende-til-ende-bekræftelse af kæden Secret → chartets default-JCasC → Security
Realm: brugeren kommer fra nøglen `jenkins-admin-user`, og passwordet fra
`jenkins-admin-password`. Havde JCasC fejlet ved opstart, ville login ikke være
muligt.

## Hvorfor

`lab.local`-navnene kommer fra `/etc/hosts`, som `bootstrap.sh --with-hosts`
lagde ind. Port-forward er den samme vej ind, uden om ingressen — god at kende,
når ingressen driller. Læs mere om
[StatefulSet, PVC og ingress](../../teori/statefulset-pvc-og-ingress.md#ind-i-uiet-to-veje-til-samme-pod).

## Relateret

- [How-to: Log ind på Jenkins](../../howto/log-ind-paa-jenkins.md)
- [Forrige trin](04-verificer-pod.md)
- [Næste trin](06-verificer-jcasc.md)
