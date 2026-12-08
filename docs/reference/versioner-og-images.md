# Versioner og images

**Verificeret:** 2026-12-08 på erstatningsmaskinen.

## Platform

| Komponent | Version eller værdi |
| --- | --- |
| OS | Debian GNU/Linux 13 `trixie` |
| Arkitektur | `x86_64` |
| Kernel | `6.12.118+deb13-amd64` |
| Hostname og node | `kristian-80xr` |
| RAM | 3,7 GiB total; 808 MiB available ved verifikationen |
| Ledig disk på workspace | 28 GiB ved verifikationen |
| k3s | `v1.37.3+k3s1` |
| kubectl | `v1.37.3` |
| Helm | `v3.22.1` |
| mdBook | `v0.5.4` |
| Container runtime | `containerd://2.3.7-k3s1` |

## Jenkins

| Komponent | Version eller image |
| --- | --- |
| Helm-chart | `5.9.68` |
| Controller-image | `docker.io/jenkins/jenkins:2.580.1-jdk21` |
| Agent-image | `jenkins/inbound-agent:3385.vf1123fb_515da_-1-jdk21` |
| Config-reload sidecar | `docker.io/kiwigrid/k8s-sidecar:2.11.2` |

Chartets fire egne plugins er pinnet gennem chartversionen. Øvrige plugins er
stadig en flydende akse, indtil plugin-listen pinnes i Fase 2.

Jenkins-controlleren findes endnu ikke på erstatningsmaskinen. Image- og
chartversionerne er verificeret gennem det committede render og den historiske
kørsel, ikke gennem en kørende controller på denne maskine.

## Kilder

- [Fase 0-værktøjsversioner](../bevis/fase-0/tool-versions.txt)
- [Fase 0-node og runtime](../bevis/fase-0/nodes.txt)
- [Jenkins-render](../bevis/fase-1/rendered.yaml)
- [Referencevalidering 2026-12-08](../bevis/fase-0/reference-validation-2026-12-08.txt)
