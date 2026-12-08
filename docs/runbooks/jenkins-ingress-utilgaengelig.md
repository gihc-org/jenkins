# Jenkins ingress utilgængelig

**Symptomer:** `jenkins.lab.local` giver timeout, `404`, `502` eller `503`.

**Status:** Forberedt; ikke afprøvet på erstatningsmaskinen.

**Relevant teori:**
[StatefulSet, PVC og ingress](../teori/statefulset-pvc-og-ingress.md)

## Første kontrol

```bash
rg -n 'jenkins\.lab\.local' /etc/hosts
kubectl get ingress -n jenkins
kubectl get svc,endpoints -n jenkins
kubectl get pods -n jenkins
kubectl get pods -n kube-system | rg traefik
```

Test Traefik uden om DNS:

```bash
curl -v -H 'Host: jenkins.lab.local' http://127.0.0.1/
```

## Skel diagnose

- Timeout eller connection refused: hosts, Traefik eller host-port.
- `404`: Host eller Ingress-rule matcher ikke.
- `502`/`503`: Traefik finder ikke en klar Service/backend.

Se Traefik-loggen:

```bash
kubectl logs -n kube-system -l app.kubernetes.io/name=traefik --tail=100
```

## Afhjælpning

Ret hosts, Ingress-host, Service eller pod-beredskab efter den konkrete fejl.

## Midlertidig adgang

```bash
kubectl port-forward -n jenkins svc/jenkins 8080:8080
```

Åbn `http://localhost:8080`.

## Relateret

- [Log ind på Jenkins](../howto/log-ind-paa-jenkins.md)
- [Port 80 eller 443 er optaget](port-80-eller-443-optaget.md)
