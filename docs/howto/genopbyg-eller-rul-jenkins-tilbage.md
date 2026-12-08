# Genopbyg eller rul Jenkins tilbage

**Mål:** Fjerne Jenkins kontrolleret og derefter genopbygge det fra git, eller
rulle tilbage uden at slette Jenkins-hjemmet.

> **Destruktivt:** `--delete-data` sletter PVC'en med jobs, builds og historik.
> Brug `--dry-run` og få eksplicit godkendelse, før den faktiske kørsel.

## Vælg rollback

Bevar data:

```bash
./lab/jenkins/rollback.sh --dry-run
./lab/jenkins/rollback.sh
```

Fjern også Jenkins-hjemmet:

```bash
./lab/jenkins/rollback.sh --dry-run --delete-data
./lab/jenkins/rollback.sh --delete-data
```

## Genopbyg fra git

```bash
helm upgrade --install jenkins jenkins/jenkins --version 5.9.68 -n jenkins \
  -f jenkins/helm-values.yaml \
  --set-file 'controller.JCasC.configScripts.lab\.yaml=jenkins/casc/jenkins.yaml'
kubectl get pods -n jenkins -w
```

## Forventet

Ved `--delete-data` findes ingen gamle jobs efter opstart. Det, der kommer op,
skal derfor kunne forklares ud fra git, chartet og den nødvendige Secret.

## Verificér

Følg [verificer JCasC](verificer-jcasc.md), og kontrollér desuden:

```bash
helm history jenkins -n jenkins
kubectl get pvc -n jenkins
```

## Vigtigt

Secret'en genskabes ikke af Helm. Efter sletning af namespacet skal
[admin-secret](opret-jenkins-admin-secret.md) oprettes igen med en ny værdi.

## Lærebog

- [Fase 1, trin 7 – Genopbyg fra git](../laerebog/fase-1/07-genopbyg-fra-git.md)
- [Bevis og genopbygning fra git](../teori/bevis-og-genopbygning.md)
