# Port 80 eller 443 er optaget

**Symptom:** En ny lokal klynge eller ingress kan ikke binde port 80 eller 443.

**Relevant teori:** [k3s og k3d](../teori/k3s-og-k3d.md)

## Første kontrol

```bash
sudo ss -ltnp | rg ':(80|443)\b'
kubectl get ingress -A
kubectl get svc -A
```

Kontrollér, om k3s' Traefik allerede bruger porten.

## Afhjælpning

Brug andre hostporte til en midlertidig testklynge, eller stop den eksisterende
lytter, hvis det er en bevidst og godkendt ændring. Stop ikke k3s' Traefik som
en rutinemæssig fejlretning, fordi det fjerner adgangen til labbets ingresser.

## Verificér

```bash
sudo ss -ltnp | rg ':(80|443)\b'
kubectl get ingress -A
```

Den valgte klynge skal kunne binde sin port, og de forventede ingresser skal
fortsat fungere.
