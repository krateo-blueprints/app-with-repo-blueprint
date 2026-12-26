---
type: Component
title: app-with-repo-blueprint
description: A small Krateo blueprint that deploys a web workload and creates one GitHub repository through github-provider-kog, in the composition's namespace.
resource: app-with-repo
tags:
  - krateo
  - blueprint
  - github
  - repository
timestamp: 2026-12-14T00:00:00+00:00
---
# app-with-repo-blueprint

A small Krateo blueprint that creates a workload and a GitHub repository together.

| | |
|---|---|
| published | `oci://ghcr.io/krateo-blueprints/charts/app-with-repo` |
| channel | blueprints |
| chart version | the release tag (`CHART_VERSION` in the source, stamped at release) |
| generated kind | `AppWithRepo`, served at `composition.krateo.io/v<version, dots as dashes>` |

It creates one Deployment (an unprivileged nginx, pinned by digest), one ClusterIP Service and one `github.krateo.io`
`Repository`. Nothing else.

Deleting the composition deletes the GitHub repository. The `Repository` is a composed object, and
github-provider-kog deletes the repository on GitHub when its CR is deleted (annotate the CR
`krateo.io/deletion-policy: orphan` to keep it; this chart does not). Everything in the repository goes with it.
If the configuration can't see the repository when the composition is deleted, only the object is removed: the repository stays at GitHub and has to be deleted there.

## Where to go next

- [overview.md](overview.md): what the chart renders and why it is built the way it is
- [configuration.md](configuration.md): every value, its limits and its default
- [usage.md](usage.md): installing and registering it
- [api.md](api.md): the generated `AppWithRepo` CRD
- [examples.md](examples.md): a composition to copy
- [release.md](release.md): how a version is released
- [log.md](log.md): what changed and why
