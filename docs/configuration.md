---
type: Configuration
title: app-with-repo configuration
description: Every value of the app-with-repo blueprint with its type, limits and default. The schema is closed: an unknown key is refused.
resource: app-with-repo
tags:
  - krateo
  - configuration
  - values
  - schema
timestamp: 2026-12-14T00:00:00+00:00
---
# Configuration

The schema (`chart/values.schema.json`) is closed at every level. `repository` is required, and inside it `org` and
`name`.

| value | type | default | limits |
|---|---|---|---|
| `repository.enabled` | boolean | `true` | create the `Repository`; only `chart/sandbox-values.yaml` sets it `false` |
| `repository.org` | string | none, required | 1 to 39 characters, letters, digits and hyphens |
| `repository.name` | string | none, required | 1 to 100 characters, letters, digits, `.`, `_`, `-` |
| `repository.description` | string | `Created by a Krateo blueprint.` | at most 350 characters |
| `repository.visibility` | string | `private` | `private` or `public`; create-only |
| `repository.configurationRef.name` | string | `github-blueprints-config` | the provider's `RepositoryConfiguration`; leave the default, the platform decides (see the overview) |
| `repository.configurationRef.namespace` | string | `krateo-system` | where that configuration lives |
| `workload.size` | string | `small` | `small`, `medium`, `large` |
| `workload.replicas` | integer | `1` | 1 to 5 |
| `image.repository` | string | nginx-unprivileged | no tag or digest |
| `image.digest` | string | the reviewed digest | `sha256:` and 64 hex characters |
| `image.pullPolicy` | string | `IfNotPresent` | `IfNotPresent`, `Always`, `Never` |
| `global` | object | injected | set by Krateo, not by hand |

`repository.org` has no default on purpose: the repository is created in the organisation the person names.
Because it and `repository.name` are required, rendering this chart needs them; every command in these docs sets them.

`chart/sandbox-values.yaml` is read by the blueprint sandbox only (its Validate step). It supplies placeholder
`repository.org` and `repository.name` (`sandbox-placeholder`) and sets `repository.enabled: false`, so the sandbox
installs the workload and never a `Repository`: that kind needs a credential the sandbox does not have and must not
create a real repository. Leave `repository.enabled` on in every real install.
