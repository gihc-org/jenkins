# Rul k3s-laboratoriet tilbage

**Mål:** Fjerne hele laboratoriemiljøet eller kun lab-namespaces og hosts ved
hjælp af det kontrollerede rollback-script.

> **Destruktivt:** Fuld rollback fjerner hele k3s-klyngen og alle volumes.
> `--keep-k3s` bevarer klyngen, men sletter stadig lab-namespaces og dermed
> Helm-releases. Kør altid `--dry-run` først, og få eksplicit godkendelse.

## Se omfanget

```bash
./lab/k3s/rollback.sh --dry-run
```

## Vælg handling

```bash
./lab/k3s/rollback.sh --keep-k3s  # behold k3s, fjern lab-namespaces og hosts
./lab/k3s/rollback.sh             # fuld rollback, kræver bekræftelse
```

## Verificér

Ved fuld rollback:

```bash
systemctl status k3s
kubectl get nodes
```

Ved `--keep-k3s`:

```bash
kubectl get nodes
kubectl get namespaces
```

## Bevis

Gem dry-run output som bevis, før en faktisk rollback udføres.

## Lærebog

- [Fase 0, trin 5 – Rollback med dry-run](../laerebog/fase-0/05-rollback-dry-run.md)
