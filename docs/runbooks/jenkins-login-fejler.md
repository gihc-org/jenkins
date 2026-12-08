# Jenkins-login fejler

**Symptomer:** Jenkins afviser `admin`, eller den forventede lokale konto
fungerer ikke.

**Status:** Forberedt; ikke afprøvet på erstatningsmaskinen.

**Relevant teori:**
[JCasC, credentials og sikkerhedsrealm](../teori/jcasc-credentials-og-sikkerhed.md)

## Første kontrol

```bash
kubectl get pod jenkins-0 -n jenkins
kubectl get secret jenkins-admin -n jenkins
kubectl get secret jenkins-admin -n jenkins \
  -o go-template='{{range $k,$v := .data}}{{$k}}{{"\n"}}{{end}}'
kubectl logs -n jenkins jenkins-0 -c jenkins --tail=200
```

Undersøg, om Secret'en indeholder `jenkins-admin-user` og
`jenkins-admin-password`. Undgå at printe passwordet i delte logs.

## Sandsynlige årsager

- Secret'en mangler eller har forkerte nøglenavne.
- Podden blev startet før Secret'en blev rettet.
- JCasC/security realm er ikke indlæst korrekt.
- Den valgte adgangsvej peger på en anden Jenkins-instans.

## Afhjælpning

Ret Secret'en eller JCasC-konfigurationen og opdater release. Hvis Secret'en er
ændret, kan StatefulSet'en have brug for en kontrolleret rollout for at læse
den nye værdi. Slet ikke PVC'en som loginfejlretning.

## Verificér

Log ind gennem
[log ind på Jenkins](../howto/log-ind-paa-jenkins.md), og bekræft samtidig
JCasC-systembeskeden.

## Relateret

- [Jenkins CrashLoopBackOff](jenkins-crashloopbackoff.md)
