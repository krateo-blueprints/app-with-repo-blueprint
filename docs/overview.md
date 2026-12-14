---
type: Architecture
title: app-with-repo-blueprint architecture
description: What the app-with-repo chart renders, how it reaches GitHub, and the security posture of its one container.
resource: app-with-repo
tags:
  - krateo
  - architecture
  - github
  - security
timestamp: 2026-12-14T00:00:00+00:00
---
# Overview

## What it renders

| kind | name | purpose |
|---|---|---|
| `apps/Deployment` | the release name | one nginx-unprivileged container; requests and limits come from `workload.size` |
| `core/Service` | the release name | ClusterIP in front of the pods |
| `github.krateo.io/Repository` | `<release>-repo` | one GitHub repository, created and owned by github-provider-kog |

`Chart.yaml` declares exactly these three in `krateo.io/creates`, and CI renders the chart and requires the two
sets to be equal.

## The repository

The `Repository` names `spec.org` and `spec.name` from the two required values, and `spec.configurationRef` from
`repository.configurationRef`. The provider's controller resolves a `configurationRef` in the CR's own
namespace unless `namespace` is given. A tenant's composition namespace holds no configuration, so the chart
names the namespace explicitly, defaulting to `krateo-system`, where the platform keeps
`github-blueprints-config`.

`visibility` and the equivalent `private` boolean are set together from `repository.visibility`. The provider honours
them at creation only. `auto_init` is true, so the repository starts with a first commit.

**Deleting the composition deletes the GitHub repository. The `Repository` is a composed object, and github-provider-kog deletes the repository on GitHub when its CR is deleted (annotate the CR `krateo.io/deletion-policy: orphan` to keep it; this chart does not). Everything in the repository goes with it.**

## The workload

A non-root, read-only-root-filesystem nginx on port 8080 with one 16Mi `/tmp` volume, all capabilities dropped,
the default seccomp profile, no service account token. Requests and limits are always set, from the size:

| size | requests | limits |
|---|---|---|
| small | 25m, 32Mi | 100m, 64Mi |
| medium | 100m, 64Mi | 250m, 128Mi |
| large | 250m, 128Mi | 500m, 256Mi |

The pod template and the `Repository` carry `krateo.io/composition-id` from `global.compositionId`.

## What the chart does not do

It declares no usage or cost metering and carries no `blueprintContract`: the platform meters the kinds it
creates, and the contract describes a blueprint that fronts an external system.
