# app-with-repo-blueprint

## What is this

A small [Krateo](https://krateo.io) blueprint that creates a small web workload **and one GitHub repository**
together, from one install form.

- one Deployment: a public `nginx-unprivileged` image pinned by digest, non-root, read-only root filesystem, all
  capabilities dropped, CPU and memory requests and limits set by a `size`, liveness and readiness probes
- one Service (`ClusterIP`)
- one `github.krateo.io` `Repository`, created through [github-provider-kog](https://github.com/krateo-blueprints/github-provider-kog)

Every object is namespaced and lives in the composition's namespace. No Secret, no NetworkPolicy, no
cluster-scoped object, no private image.

## Read this before you install

- **It creates a real GitHub repository** in the organisation you name. Use an organisation meant for this.
- **The repository is kept.** Deleting the composition (or its namespace) removes the `Repository` object, not the repository at GitHub: the chart annotates the object `krateo.io/deletion-policy: orphan`. A kept repository no longer carries the tags the platform had set on it. When it is no longer wanted, an administrator deletes it: at GitHub after the composition is gone, or, before deleting the composition, by removing that annotation from the `Repository` object and then deleting the composition (check right before that the annotation is still gone; the configuration must be able to see the repository, otherwise it stays). Use a name that is not in use yet ([look first](docs/usage.md#look-first)).
- **After removal one `Lease` stays:** After removal one Lease named `<version>.<plural>.composition.krateo.io` stays in `krateo-system`; it is an expired lock without any function, and it is reused if the package is installed again (core-provider#1076).
- **`visibility` is applied at creation only.** The provider never reconciles it, so editing it on the composition
  does nothing. Change it at GitHub.
- **It needs github-provider-kog** and a `RepositoryConfiguration` that authenticates it. By default the chart
  names `github-blueprints-config` in `krateo-system` (`repository.configurationRef`).
- **Metering is the platform's.** This chart declares nothing about usage or cost: the platform decides what to
  meter from the kinds it creates.
- **It does not adopt blueprint contract v2.** The contract's identity, role, SSO, health and ticketing sections
  describe a blueprint that fronts an external system; this one doesn't, so it carries no `blueprintContract`.

## What an install creates

`krateo.io/creates` in `Chart.yaml` lists the kinds as counts (`1 apps/Deployment`, `1 core/Service`, `1 github.krateo.io/Repository`);
what each one is:

| kind | what it is |
|---|---|
| `apps/Deployment` | a small web workload with CPU and memory requests |
| `core/Service` | a cluster-internal address for the workload |
| `github.krateo.io/Repository` | one GitHub repository in the organisation you name |

## Install

Published to `oci://ghcr.io/krateo-blueprints/charts/app-with-repo`, on the marketplace channel `blueprints`.

```sh
helm install shop oci://ghcr.io/krateo-blueprints/charts/app-with-repo --version <version> \
  --namespace my-team --set repository.org=<your-org> --set repository.name=shop-code
```

As a composition, core-provider generates the `AppWithRepo` kind from the chart's schema; see [docs/usage.md](docs/usage.md).

## Configure

| value | default | what it is |
|---|---|---|
| `repository.org` | none, required | the GitHub organisation |
| `repository.name` | none, required | the repository name |
| `repository.visibility` | `private` | `private` or `public`, create-only |
| `repository.description` | a sentence | the repository description |
| `repository.configurationRef` | `github-blueprints-config` in `krateo-system` | the provider's `RepositoryConfiguration`; leave the default, the platform decides |
| `workload.size` | `small` | `small`, `medium` or `large`: sets requests and limits |
| `workload.replicas` | `1` | pod replicas |
| `image.*` | nginx-unprivileged, by digest | the image; a tag is refused |

The schema is closed: an unknown value is refused. See [docs/configuration.md](docs/configuration.md).

## Examples

[examples/basic](examples/basic) is an `AppWithRepo` with a private repository and a medium workload.

## Docs

- [docs/overview.md](docs/overview.md): what the chart renders and why
- [docs/configuration.md](docs/configuration.md): every value, its limits and default
- [docs/usage.md](docs/usage.md): installing and registering it
- [docs/api.md](docs/api.md): the generated kind and served version
- [docs/examples.md](docs/examples.md): the examples
- [docs/release.md](docs/release.md): how to release, and the tag rule
- [docs/log.md](docs/log.md): what changed and why

## Develop & release

```sh
helm plugin install https://github.com/helm-unittest/helm-unittest --version 1.2.1
helm unittest "$(hack/stamp.sh)"      # the chart's tests, on a copy with the version stamped
helm lint --strict "$(hack/stamp.sh)" --set repository.org=example-org --set repository.name=example-repo
```

`lint.yaml` must pass on a commit before `release-oci.yaml` will publish it. Then tag `X.Y.Z` on `main`: the tag is
the published chart version, stamped into `Chart.yaml` and the CompositionDefinition. See [docs/release.md](docs/release.md).

Licensed under the Apache License 2.0.
