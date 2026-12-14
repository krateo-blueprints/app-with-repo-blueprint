---
type: Example
title: Basic app-with-repo example
description: An AppWithRepo composition with a private repository and a medium workload.
resource: app-with-repo
tags:
  - krateo
  - example
timestamp: 2026-12-14T00:00:00+00:00
---
# Basic example

[composition.yaml](composition.yaml) is an `AppWithRepo` named `shop`. Replace `example-org` with an organisation meant
for this: applying it creates a real GitHub repository, and deleting it deletes that repository.

```sh
kubectl apply -f composition.yaml
kubectl -n my-team get repositories.github.krateo.io
```

Replace `v0-1-0` with the served version of the release you installed (the chart version with dots as dashes).
