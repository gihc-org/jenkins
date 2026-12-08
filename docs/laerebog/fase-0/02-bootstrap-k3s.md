# Trin 2 – Bootstrap k3s og Helm

Tilbage til [Fase 0](index.md).

**Status:** Gennemført på erstatningsmaskinen 2026-12-04.

## Gør

```bash
export PATH="$HOME/.local/bin:$PATH"
git config core.hooksPath .githooks
./lab/k3s/bootstrap.sh --with-hosts
```

## Forventet

Bootstrap gennemfører uden fejl. k3s og Helm installeres, hvis de mangler,
namespaces oprettes, og `*.lab.local`-posterne lægges i `/etc/hosts`.

`~/.kube/config` oprettes automatisk ud fra `/etc/rancher/k3s/k3s.yaml`, når k3s
er startet.

## Hvorfor

Fase 0 leverer fundamentet, men installer ikke Jenkins. Bootstrap skal være
idempotent, så samme kommando kan genskabe eller reparere den lokale del af
laboratoriet uden manuelle trin.

## Skriv

Gem den rå kørsel og de efterfølgende verifikationer i `docs/bevis/fase-0/`.

## Relateret

- [How-to: Bootstrap laboratoriemiljøet](../../howto/bootstrap-laboratoriemiljoet.md)
- [Forrige trin](01-forbered-repo-og-vaerktoejer.md)
- [Næste trin](03-verificer-klynge-og-kubeconfig.md)
