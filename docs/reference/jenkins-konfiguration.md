# Jenkins-konfiguration

**Verificeret:** 2026-12-08 mod committede values, JCasC og render. Jenkins er
endnu ikke installeret på erstatningsmaskinen.

## Release

| Felt | Værdi |
| --- | --- |
| Helm-release | `jenkins` |
| Namespace | `jenkins` |
| Chart | `jenkins/jenkins` version `5.9.68` |
| JCasC-fil | `jenkins/casc/jenkins.yaml` |

## Controller

| Felt | Værdi |
| --- | --- |
| Image | `docker.io/jenkins/jenkins:2.580.1-jdk21` |
| Pull policy | `IfNotPresent` |
| Executors | `0` |
| CPU request / limit | `250m` / `2` |
| Memory request / limit | `1Gi` / `2Gi` |
| Service type | `ClusterIP` |
| Ingress class | `traefik` |
| Ingress host | `jenkins.lab.local` |

## Persistens

| Felt | Værdi |
| --- | --- |
| PVC | Aktiveret |
| StorageClass | `local-path` |
| Access mode | `ReadWriteOnce` |
| Størrelse | `8Gi` |

## Serviceaccounts og RBAC

| Navn | Formål |
| --- | --- |
| `jenkins` | Controllerens ServiceAccount |
| `jenkins-agent` | Kortlivede agent-pods |
| `rbac.create` | `true` |
| `rbac.readSecrets` | `false` |

## Plugins

Chartet pinner `kubernetes`, `workflow-aggregator`, `git` og
`configuration-as-code`.

`additionalPlugins` er stadig flydende:

- `job-dsl`
- `github`
- `github-branch-source`
- `credentials-binding`
- `timestamper`
- `ws-cleanup`

Plugin-listen skal pinnes i Fase 2.

## Jenkins Kubernetes-cloud

| Felt | Værdi |
| --- | --- |
| Cloud-navn | `k3s` |
| API fra pod | `https://kubernetes.default.svc.cluster.local` |
| Jenkins URL | `http://jenkins.jenkins.svc.cluster.local:8080` |
| Agent tunnel | `jenkins-agent.jenkins.svc.cluster.local:50000` |
| Container cap | `6` |
| Template | `shell`, label `linux` |
| Agent-image | `jenkins/inbound-agent:3385.vf1123fb_515da_-1-jdk21` |
| Agent CPU request / limit | `200m` / `1` |
| Agent memory request / limit | `512Mi` / `1536Mi` |

Registry-credentials er bevidst deaktiveret, indtil den nødvendige Secret og
Fase 3 findes.

## Kilder

- [Helm values](https://github.com/gihc-org/jenkins/blob/trunk/jenkins/helm-values.yaml)
- [JCasC](https://github.com/gihc-org/jenkins/blob/trunk/jenkins/casc/jenkins.yaml)
- [Rendered manifest](../bevis/fase-1/rendered.yaml)
