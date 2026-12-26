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

## Unreleased: the repository is kept

- The `Repository` carries `krateo.io/deletion-policy: orphan`, so deleting the composition keeps the repository at GitHub. Existing
  applications get the annotation at the upgrade.
- usage.md says how to check a repository name before ordering, and how an administrator deletes a kept repository.

## Unreleased: the platform names the provider configuration

`repository.configurationRef` is checked against the platform's `githubConfiguration` and `githubConfigurationNamespace` (see the
overview page). **Before updating:** an application that names another configuration than the default stops at the update until the
platform sets the key to the configuration it uses. The refusal changes nothing that exists.

## Unreleased: runs-on and the vocabulary check

`krateo.io/runs-on: github,any-cluster` (PUBLISHING.md rule 24: the repository lives on GitHub, the workload runs on any cluster). New
`hack/check_marketplace.py` holds kind, category, maturity and runs-on to the Marketplace vocabulary, which lint fetches from the
charts repository at a pinned commit; an outcome without a runs-on fails it. kind, category and maturity were already right.

## Unreleased: krateo.io/creates in the count form

`krateo.io/creates` is now `1 apps/Deployment`, `1 core/Service`, `1 github.krateo.io/Repository`: the form PUBLISHING.md rule 20 defines
(`<count> <group>/<Kind>`, sorted) and the one the portal reads. Releases 0.1.2 to 0.1.4 carried `group/Kind: description` lines, which the portal
leaves out as lines that do not parse, so it showed "unknown" for what the blueprint creates. The descriptions moved to the README ("What an install
creates"), because a description cannot be derived from a render and rots. `hack/check_creates.py` now holds the grammar, the sort order and the
counts to the default render (with the two required repository values supplied), and its self-test runs first.

## Unreleased: tags become GitHub custom properties

New `templates/tag-properties.yaml`: one `RepoCustomPropertyValue` per tag the platform mirrors (ConfigMap
`cmp-tag-properties`) that the composition carries as a label. Both reads are `lookup`s, so a render without a cluster
or without the ConfigMap is unchanged and `krateo.io/creates` is unchanged. The property definitions are not created
here. Needs github-provider-kog 0.23.0 or later with the `RepoCustomPropertyValue` kind and its configuration.

## Unreleased: sandbox-values.yaml, so the sandbox Validate passes

The blueprint sandbox validates `values.yaml` plus an optional chart-root `sandbox-values.yaml` against
`values.schema.json` before installing. The two required repository values have no default and the chart shipped no
`sandbox-values.yaml`, so Validate failed with `preflight:sandbox-values:schema`. The sandbox also waits for every
rendered kind that has a Ready condition, and the `Repository` cannot become Ready there (no credential, no
RepositoryConfiguration), so it would have failed `install:not-ready:repository/...` next.

- `chart/sandbox-values.yaml` supplies placeholder `repository.org` and `repository.name` and sets
  `repository.enabled: false`.
- New value `repository.enabled` (boolean, default `true`): `false` omits the `Repository`. The default render is
  unchanged. The next release is 0.1.3.

## Unreleased: render with the ci values at pull-request time

Tag 0.1.0 failed the release's image gate (`verify-images / chart-images`): the gate renders the chart with
`helm template` and the chart's own values, and the two required repository values have no default, so the render
was refused by the schema. Nothing was published; the next release is 0.1.1.

- `chart/ci/default-values.yaml` supplies the minimal values (example organisation and name) that the gate, and
  Helm's chart-testing convention, pass to `helm template`. The schema is unchanged: the two values stay required.
  `ci/` is in `.helmignore`, so the file is not in the published package.
- `lint.yaml` now calls the same shared `chart-images.yaml`, pinned to the same `.github` version as `release-oci.yaml`,
  on pull requests and pushes to main. Before, lint rendered the chart with `--set` values of its own, a path the
  release gate never takes, so the defect passed lint and failed only at release.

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
