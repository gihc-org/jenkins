# Trin 5 – Afprøv rollback med dry-run

Tilbage til [Fase 0](index.md).

**Status:** Gennemført på erstatningsmaskinen 2026-12-05.

## Gør

Kør altid dry-run først:

```bash
./lab/k3s/rollback.sh --dry-run
```

Undersøg derefter udskriften, før en faktisk rollback overvejes:

```bash
./lab/k3s/rollback.sh --keep-k3s    # behold klyngen, fjern kun lab-namespaces + hosts
./lab/k3s/rollback.sh               # fuld rollback (spørger om bekræftelse)
```

## Forventet

Dry-run viser de planlagte handlinger med `(dry-run)` uden at udføre dem. En
fuld rollback fjerner namespaces, `*.lab.local`-linjerne i `/etc/hosts`, den
k3s-genererede kubeconfig og til sidst selve k3s.

## Hvorfor

Fasen kan rulles tilbage med
[`lab/k3s/rollback.sh`](https://github.com/gihc-org/jenkins/blob/trunk/lab/k3s/rollback.sh).
Dry-run gør omfanget og de data, der ville gå tabt, synlige, før nogen
destruktive kommandoer køres.

## Skriv

Udskriften af dry-run ligger i `docs/bevis/fase-0/rollback-dryrun.txt`. Kørslen
2026-12-05 viste en fuld rollback af k3s, hosts-linjerne og kubeconfig som
planlagte handlinger. Alle destruktive kommandoer blev vist med `(dry-run)` og
udførtes ikke.

En faktisk rollback på den oprindelige maskine er nævnt i logbogen, men opfylder
ikke kravet om den arkiverede dry-run.

## Relateret

- [How-to: Rul k3s-laboratoriet tilbage](../../howto/rul-k3s-laboratoriet-tilbage.md)
- [Forrige trin](04-gem-bevis.md)
- [Næste trin](06-forstaaelse-og-luk-fasen.md)
