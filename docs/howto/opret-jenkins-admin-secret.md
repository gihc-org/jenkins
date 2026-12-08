# Opret Jenkins admin-secret

**Mål:** Oprette den Secret, som Jenkins-chartet bruger til den lokale
admin-bruger.

**Forudsætninger:** Namespace `jenkins` findes, og `jenkins-admin` er ikke
allerede oprettet.

## Kontrollér først

```bash
kubectl get namespace jenkins
kubectl get secret jenkins-admin -n jenkins
```
Det sidste kald skal give `NotFound`, hvis Secret'en endnu ikke findes.

## Gør

```bash
kubectl create secret generic jenkins-admin -n jenkins \
  --from-literal=jenkins-admin-user=admin \
  --from-literal=jenkins-admin-password="$(openssl rand -base64 18)"
```

## Forventet

`secret/jenkins-admin created`.

## Verificér uden at vise passwordet

```bash
kubectl get secret jenkins-admin -n jenkins \
  -o go-template='{{range $k,$v := .data}}{{$k}}{{"\n"}}{{end}}'
```

Output skal vise `jenkins-admin-user` og `jenkins-admin-password`.

## Sikkerhed

Secret'en er base64-kodet i k3s' datastore, ikke nødvendigvis krypteret.
Passwordet må ikke skrives i git, logs eller dokumentation. Miljøet kan derfor
ikke genskabes fuldt ud fra git, før Vault eller en tilsvarende secret-manager
indføres i Fase 6.

## Lærebog

- [Fase 1, trin 2 – Opret admin-secret](../laerebog/fase-1/02-opret-admin-secret.md)
- [JCasC, credentials og sikkerhedsrealm](../teori/jcasc-credentials-og-sikkerhed.md)
