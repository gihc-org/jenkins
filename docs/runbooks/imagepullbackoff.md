# ImagePullBackOff

**Symptom:** En pod viser `ImagePullBackOff` eller `ErrImagePull`.

**Relevant teori:** [Containerd og Docker](../teori/containerd-og-docker.md)

## Første kontrol

```bash
kubectl describe pod <pod> -n <namespace>
sudo k3s crictl images
```

Læs poddens Events og kontrollér image-navn, tag og pull-policy.

## Sandsynlige årsager

- Image-navnet eller tagget findes ikke.
- Registry-adgang eller credentials fejler.
- Et lokalt bygget image er ikke importeret eller publiceret.
- Image ligger i en Docker- eller podman-store, som k3s' containerd ikke deler.

## Afhjælpning

Publicér image til et registry, som klyngen kan hente fra. I et lokalt
testforløb kan et image-arkiv importeres:

```bash
sudo k3s ctr images import <image-arkiv>
sudo k3s crictl images
```

Kontrollér, at det image-navn og tag, pod-manifestet refererer til, faktisk
fremgår af listen.

## Verificér

```bash
kubectl get pod <pod> -n <namespace>
kubectl describe pod <pod> -n <namespace>
```

Podden skal forlade pull-fejlen og fortsætte gennem container-opstart.

## Eskalering

Hvis registryadgang, credentials eller image-signatur er årsagen, eskalér til
den, der ejer registry og credential-rotation. Undgå at ændre image-tag uden at
forstå, hvilken version der var ønsket.
