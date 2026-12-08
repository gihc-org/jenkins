# Log ind på Jenkins

**Mål:** Åbne Jenkins gennem ingress eller port-forward og logge ind med den
lokale admin-konto.

**Forudsætninger:** `jenkins-admin` findes, og Jenkins-podden er klar.

## Vælg adgangsvej

Foretrukket:

```text
http://jenkins.lab.local
```

Hvis ingress eller hosts-opslag ikke virker:

```bash
kubectl port-forward -n jenkins svc/jenkins 8080:8080
```

Åbn derefter `http://localhost:8080`.

## Hent login

```bash
kubectl get secret jenkins-admin -n jenkins \
  -o jsonpath='{.data.jenkins-admin-user}' | base64 -d; echo
kubectl get secret jenkins-admin -n jenkins \
  -o jsonpath='{.data.jenkins-admin-password}' | base64 -d; echo
```

Behandl terminaloutput som en credential. Det må ikke kopieres til logs eller
dokumentation.

## Forventet

Jenkins' forside vises efter login. Hvis login afvises, se
[Jenkins-login fejler](../runbooks/jenkins-login-fejler.md).

## Lærebog

- [Fase 1, trin 5 – Log ind](../laerebog/fase-1/05-log-ind.md)

## Relateret

- [Jenkins ingress utilgængelig](../runbooks/jenkins-ingress-utilgaengelig.md)
