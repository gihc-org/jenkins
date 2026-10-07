# AGENTS.md

Instructions for coding agents working in this repository.

## What this repo is

A **learning and portfolio lab**: a miniature "Jenkins as a Service" (JaaS)
platform built on a single-node **k3s** cluster on this machine. It exists so
the owner can refresh hands-on Jenkins skills (pipelines, JCasC, Kubernetes
integration, SRE-style troubleshooting) ahead of interviews for a
DevOps/SRE role focused on Jenkins + JCasC + Kubernetes.

Context lives in two source files – read them before making design choices:

- `Opslag` – the job posting (Danish). Its "kernekompetencer" section is the
  requirements baseline.
- `2026-09-22_ufst-2-jenkins.toml` – the owner's CV and the source of truth for
  prior experience.

`PLAN.md` is the roadmap (Danish). Every task should map to a phase in it. If a
task does not map to a phase, say so before proceeding. `PLAN.md` defines the
four parts every phase has: Mål, Opgaver, **Bevis** (the run/output that proves
the phase works) and **Selvtest** (recall questions the owner answers in their
own words). Configuration files are input, not evidence.

Current state: Phase 0 is done (k3s running, git history started) and Phase 1
config exists in `jenkins/` but has **not** been validated against a live chart
(no helm/network in the sandbox). `pipelines/`, `shared-library/`, `apps/` and
`tests/` have not been built yet.

## Environment facts

These are verified and shape the design. Do not "fix" them by installing
heavier alternatives without asking.

- OS: Linux Mint 22.3 (Ubuntu 24.04 base), kernel 7.x, 8 CPUs, 7 GB RAM
  (~1.8 GB free right now), 338 GB free disk.
- `kubectl` v1.37 and OpenJDK 21 and Python 3.12 are installed.
- `k3s`, `helm`, `groovy`, `maven`, `jq`, `yq` are **not** installed.
- `docker` is a **podman emulation with no daemon**. Do not assume a Docker
  socket. Build images with Kaniko, BuildKit rootless, or podman inside a pod.
- RAM is the binding constraint. Always set CPU/memory limits on Jenkins and on
  agent pods, and prefer lightweight components (Nexus or `registry:2` over
  Artifactory OSS).
- Installing k3s and helm needs network access and root; those installers run
  outside the normal sandbox.

## Target architecture

k3s single node running: Jenkins controller (Helm chart, configured entirely by
JCasC from git), ephemeral Jenkins agent pods via the Kubernetes plugin, a
private image registry, Gitea for local Git webhooks, Vault for secrets, and a
quality gate (SonarQube or a lighter lint fallback). See `PLAN.md` section 3
for the diagram.

Design rule: **the environment must be reproducible from git**. Anything set
in the Jenkins UI by hand is treated as drift and should be moved into JCasC.

## Layout conventions

Put new work in the directory that matches its kind, following the tree in
`PLAN.md` section 4. In short:

- `lab/` – cluster and infrastructure bootstrap (k3s, registries, Gitea, Vault).
- `lab/lib/common.sh` – shared helpers (logging, `confirm`, `run`) that every
  lab script sources, so bootstrap and rollback behave the same way.
- `lab/<component>/rollback.sh` – every phase ships a rollback next to its
  bootstrap. See `PLAN.md` "Rollback pr. fase" for the per-phase table.
- `jenkins/helm-values.yaml` – Helm chart values, including resource limits.
- `jenkins/casc/` – JCasC YAML. This is the contract for controller config.
- `pipelines/` – `*.Jenkinsfile` per sample app.
- `shared-library/` – Groovy shared library (`vars/` and `src/`).
- `apps/` – small sample applications used as build targets.
- `tests/` – JenkinsPipelineUnit tests for the shared library.
- `docs/` – `arkitektur.md`, `runbooks/`, `logbog.md`.
- `docs/faser/fase-N.md` – the per-phase worksheet: task checklist, evidence
  pointers and the owner's own self-test answers. This is where answers go.
- `docs/bevis/fase-N/` – captured evidence (logs, rendered manifests,
  screenshots). Plain output; safe to commit, see `.gitignore`.

## Conventions

- Docs and commit-message prose: **Danish** (the owner's working language).
- Code, identifiers, filenames, and code comments: **English**.
- Shell scripts: Bash, `set -euo pipefail`, idempotent where practical, and
  pass `shellcheck`.
- YAML: 2-space indent; keep JCasC and Helm values separated by concern.
- Pin versions (Jenkins chart, plugins, images) so the lab is reproducible.

## Bring-up and checks

- Bootstrap the cluster with `lab/k3s/bootstrap.sh`, then verify with
  `kubectl get nodes` and `kubectl get pods -A`.
- Lint what can be linted before declaring work done:
  `yamllint jenkins/`, `shellcheck -x lab/**/*.sh` (`-x` is required so
  shellcheck follows the sourced `lab/lib/common.sh`), and
  `mvn -f tests/pom.xml test` (JenkinsPipelineUnit) once those exist.

## Testing expectations

- Shared-library logic must have JenkinsPipelineUnit tests under `tests/`.
- Pipelines should run their sample app's own tests as a stage.
- Prefer a real, runnable check over a description of one. If something cannot
  be verified in the sandbox (for example, installing k3s), state that clearly
  and give the exact command the owner should run.

## Secrets policy

- **Never** commit secrets, tokens, kubeconfigs, or `.env` files. They are
  covered by `.gitignore`; extend it if a new secret-bearing file appears.
- Keep secrets in Vault (Phase 6) or Kubernetes Secrets referenced indirectly,
  and reference them from JCasC/Helm by name – never by value.
- Any credential that is used while testing must be an obvious throwaway
  (`changeme`, `lab-only`) and never a real account.

## Git workflow

- Small, focused commits with messages that state the phase, e.g.
  `fase 1: JCasC-basis for Jenkins-controller`.
- One issue per phase milestone when working with a tracker.
- Phase 0 is committed. Keep using phase-prefixed messages, e.g. a phase-1
  follow-up would be `fase 1: verificér JCasC mod live chart`.

## Safety

- Do **not** run destructive cluster operations (`k3s-uninstall.sh`,
  `kubectl delete namespace`, wiping PVs) without explicit approval. Ask first.
- Rollback scripts under `lab/` are destructive by design. Always show the
  owner a `--dry-run` first, state what data would be lost, and get approval
  before anything runs without `--dry-run`.
- Do not change host-wide settings or package state beyond what a phase
  requires.
- Respect the memory budget: check `free -h` before scheduling heavy installs,
  and do not run two heavy components at once.

## Definition of done (per task)

1. It maps to a phase in `PLAN.md`.
2. Configuration/code is committed in the right directory.
3. The environment can be rebuilt from git without manual UI steps.
4. There is at least one artifact that proves it works (log, screenshot,
   passing job, or test).
5. `docs/logbog.md` has a short entry.
6. The phase has a rollback (a script under `lab/<component>/rollback.sh`, or a
   documented `git revert` for code-only phases) and it has been dry-run.
