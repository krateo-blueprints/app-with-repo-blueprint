---
type: Log
title: app-with-repo changelog
description: Notable changes to the app-with-repo blueprint, with the decisions behind each.
resource: app-with-repo
tags:
  - krateo
  - changelog
  - log
timestamp: 2026-12-14T00:00:00+00:00
---
# Log

## Unreleased: initial

Created 2026-12-14.

A small blueprint that creates a workload and one GitHub repository together.

### Decisions

**The repository is always created.** It is not optional: `krateo.io/creates` is checked against the default render,
which cannot declare a kind that only appears under non-default values.

**`repository.org` has no default, and both it and `repository.name` are required.** The schema refuses a values
file without them. The consequence is that a render of the chart with only its own `values.yaml` fails, so
`lint.yaml` and the unit tests supply the two values when they render, and the creates check runs on that render.

**`configurationRef.namespace` is set, defaulting to `krateo-system`.** The provider resolves a configuration in the
CR's own namespace unless a namespace is given (rest-dynamic-controller, `processConfigurationRef`), and a tenant's
namespace holds none.

**`visibility` and `private` are both set from one value.** The provider honours them at creation only.

**No metering and no blueprint contract.** The platform meters by the kinds the chart creates; the contract's
sections describe a blueprint that fronts an external system.

**The image is pinned by digest and the schema refuses a tag.**
