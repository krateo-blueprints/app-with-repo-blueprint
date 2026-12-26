---
type: Usage
title: Using the app-with-repo blueprint
description: Installing the app-with-repo blueprint as a composition or with helm, what it needs first, and what deleting it does.
resource: app-with-repo
tags:
  - krateo
  - usage
  - install
timestamp: 2026-12-14T00:00:00+00:00
---
# Usage

## Needs first

github-provider-kog installed in the cluster (the `repositories.github.krateo.io` CRD), with a
`RepositoryConfiguration` the chart can name, by default `github-blueprints-config` in `krateo-system`, whose token
may create repositories in the organisation you choose.

## As a composition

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

## With helm

```sh
helm install shop oci://ghcr.io/krateo-blueprints/charts/app-with-repo --version 0.1.0 \
  --namespace my-team --set repository.org=<your-org> --set repository.name=shop-code
kubectl -n my-team get repositories.github.krateo.io
```

## Deleting

Deleting the composition deletes the GitHub repository. The `Repository` is a composed object, and github-provider-kog deletes the repository on GitHub when its CR is deleted (annotate the CR `krateo.io/deletion-policy: orphan` to keep it; this chart does not). Everything in the repository goes with it. Deleting the namespace deletes the composition and so the repository too.
If the configuration can't see the repository when the composition is deleted, only the object is removed: the repository stays at GitHub and has to be deleted there.

## Changing visibility

`repository.visibility` is applied once, at creation. To change it, delete the composition (which deletes the
repository) and create a new one with the other value.

## Tags on the repository

The platform's tags (labels on the composition, governed by the platform's tag policy) become custom properties of the repository, one
`RepoCustomPropertyValue` per tag key the platform mirrors. The behaviour below was tested against a stand-in for GitHub's API.

- **The GitHub App lacks the permission for custom properties.** The repository is created. The composition is not Ready and names the tag
  resources, whose status says `AuthorizationDenied`. When the permission is granted the tags arrive by themselves (107 s in the test); nobody
  has to do anything.
- **The platform's list of tag keys is withdrawn and published again.** The tags come back from the labels (62 s in the test). A property that
  did not come from the platform is never touched.
- **Known limit.** A tag removed while the permission is missing stays on GitHub, and the composition still shows Ready: only the tag resource
  itself shows the error, and it finishes by itself once the permission is back. When a tag on GitHub differs from the composition's, look at the
  `RepoCustomPropertyValue` objects carrying the label `krateo.io/composition-id=<id>`.

## Testing

A render and unit test needs no cluster: `helm unittest "$(hack/stamp.sh)"`. An install test creates a real
GitHub repository, so run it only against an organisation meant for it.
