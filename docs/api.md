---
type: API
title: app-with-repo API
description: The AppWithRepo CRD that core-provider generates from this chart's values.schema.json, and how its served version follows the chart version.
resource: app-with-repo
tags:
  - krateo
  - api
  - crd
  - schema
timestamp: 2026-12-14T00:00:00+00:00
---
# API

core-provider reads `chart/compositiondefinition.yaml`, pulls the chart and generates a CRD from
`values.schema.json`:

| | |
|---|---|
| group | `composition.krateo.io` |
| kind | `AppWithRepo` (the chart name, `app-with-repo`, in Pascal case) |
| version | the chart version with dots as dashes: `0.1.0` is `v0-1-0` |
| scope | namespaced |

`spec` holds the chart's values: `repository.org` and `repository.name` are required. The composition creates a
`Deployment`, a `Service` and a `github.krateo.io/v2022-11-28` `Repository` in its own namespace.
