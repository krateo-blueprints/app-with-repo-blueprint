---
type: ExampleIndex
title: app-with-repo examples
description: Index of runnable examples for the app-with-repo blueprint.
resource: app-with-repo
tags:
  - krateo
  - examples
timestamp: 2026-12-14T00:00:00+00:00
---
# Examples

- [examples/basic](../examples/basic): an `AppWithRepo` with a private repository and a medium workload.

```yaml
apiVersion: composition.krateo.io/v0-1-0   # v<chart version, dots as dashes>
kind: AppWithRepo
metadata:
  name: shop
  namespace: my-team
spec:
  repository:
    org: <your-org>
    name: shop-code
  workload:
    size: medium
```
