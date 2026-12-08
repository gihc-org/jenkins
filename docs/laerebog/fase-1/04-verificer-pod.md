# Trin 4 – Se podden blive klar

Tilbage til [Fase 1](index.md).

**Status:** Gennemført på den oprindelige maskine. Der findes endnu ingen
Jenkins-pod på erstatningsmaskinen.

## Gør

```bash
kubectl get pods -n jenkins -w
```

Tryk `Ctrl-C`, når podden er `Running`.

## Forventet

`jenkins-0` går gennem et par init-containere og ender som `2/2 Running`. Det
tager typisk 1–3 minutter. `Init:0/1` og `PodInitializing` undervejs er helt
normalt.

## Hvorfor

Jenkins er et `StatefulSet`, ikke en almindelig Deployment. Det giver podden et
fast navn og en fast PVC, så jobs og historik overlever en genstart — men det
betyder også, at den starter langsommere end en simpel pod. Læs mere om
[StatefulSet, PVC og ingress](../../teori/statefulset-pvc-og-ingress.md#podden-bliver-klar-statefulset-ikke-deployment).

## Skriv

```bash
kubectl get pods -n jenkins > docs/bevis/fase-1/pods.txt
```

**Læs `AGE`-kolonnen.** Den siger, hvornår *podden* blev oprettet — ikke hvornår
releasen blev opdateret. `helm upgrade` uden `--wait` vender tilbage, før
rollout'en er færdig, så de to tal kan være vidt forskellige. Er `AGE` ældre end
den seneste revision i `helm history jenkins -n jenkins`, er der ikke rullet
noget ud. Det er *korrekt*, når values er uændrede — en upgrade uden ændringer
rører ikke podden, fordi pod-template og `checksum/config` er de samme — og et
advarselstegn, når de ikke er. Tjek hvad der faktisk kører:

```bash
kubectl get pod jenkins-0 -n jenkins \
  -o jsonpath='{.spec.containers[*].image}{"\n"}'
```

Står der `docker.io/jenkins/jenkins:2.580.1-jdk21`, kører podden det,
konfigurationen foreskriver. Står der `lts-jdk21`, er podden fra før pin'en, og
den skal rulles med `kubectl rollout restart statefulset/jenkins -n jenkins`.

**Udfald:** podden kører `docker.io/jenkins/jenkins:2.580.1-jdk21` og
`docker.io/kiwigrid/k8s-sidecar:2.11.2` — de samme to images, som
`rendered.yaml` foreskriver. `AGE 47h` er derfor ikke en forsinket rollout:
revision 1 og 2 havde identisk pod-template, fordi begge kørsler brugte de
pinnede values, og så havde StatefulSet'en intet at rulle ud. Det er
[idempotensen](../../teori/helm-chart-og-release.md#idempotens-hvorfor---version-og-en-fast-tag)
fra teorien bekræftet i virkeligheden.

## Relateret

- [How-to: Installér eller opdatér Jenkins](../../howto/installer-eller-opdater-jenkins.md)
- [Forrige trin](03-installer-jenkins.md)
- [Næste trin](05-log-ind.md)
