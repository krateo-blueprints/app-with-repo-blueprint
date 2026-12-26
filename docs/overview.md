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

The platform decides the configuration. It can set one for a namespace (`krateo-system/project-binding-<namespace>`) or for all
of them (`krateo-system/cmp-project-binding-settings`), with the keys `githubConfiguration` and `githubConfigurationNamespace`
(default `krateo-system`); the namespace's own object wins. `repository.configurationRef` stays at its default or repeats what
the platform set. Any other value stops the render, also where the platform sets nothing.

`visibility` and the equivalent `private` boolean are set together from `repository.visibility`. The provider honours
them at creation only. `auto_init` is true, so the repository starts with a first commit.

**The repository is kept.** Deleting the composition (or its namespace) removes the `Repository` object, not the repository at GitHub: the chart annotates the object `krateo.io/deletion-policy: orphan`. A kept repository no longer carries the tags the platform had set on it. When it is no longer wanted, an administrator deletes it: at GitHub after the composition is gone, or, before deleting the composition, by removing that annotation from the `Repository` object and then deleting the composition (check right before that the annotation is still gone; the configuration must be able to see the repository, otherwise it stays).

## Tags as GitHub custom properties

A composition's tags are Kubernetes labels. Where the platform mirrors tags to GitHub, the chart also renders one
`github.krateo.io/RepoCustomPropertyValue` per mirrored tag the composition carries with a non-empty value, which
sets that custom property on the repository (`<release>-prop-<key>-<hash>`, same configuration as the `Repository`).

- The mirrored keys are listed in the ConfigMap `cmp-tag-properties` (key `keys`, one per line or comma separated)
  in the Krateo namespace, which the platform writes. Without that ConfigMap the chart renders nothing extra, so an
  install elsewhere behaves exactly as before.
- The property **definitions** (name, allowed values or pattern) are not created here: they exist once per GitHub
  organisation, at platform level. This chart never defines or deletes one. A value GitHub refuses (outside the
  property's allowed values or pattern) is not applied: GitHub keeps the old value (or none). The composition is
  then not Ready, with "1 of N managed children are not ready: repocustompropertyvalues/<namespace>/<name>", and
  that `RepoCustomPropertyValue` shows `Synced=False`, "update failed: unexpected status: 422: invalid status code:
  422". GitHub's own sentence about the refused value is not in the resource's status, only in the provider's log.
- The composition's labels are read back with `lookup` (the global values Krateo injects name the composition), so
  they are not part of `values.yaml`. A label edit reaches GitHub within about two resyncs, not instantly.
- Deleting a `RepoCustomPropertyValue` (a tag removed, or the composition deleted) unsets that one property on that
  one repository.
- `krateo.io/creates` does not list `RepoCustomPropertyValue`: it is rendered only where a cluster has the ConfigMap
  and the composition, which an offline render does not have.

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
