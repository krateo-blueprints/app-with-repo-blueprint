---
type: Runbook
title: Releasing the app-with-repo blueprint
description: The tag rule, what release-oci does and refuses, and how to rehearse a release.
resource: app-with-repo
tags:
  - krateo
  - release
  - runbook
  - oci
timestamp: 2026-12-14T00:00:00+00:00
---
# Release

## The tag rule

Tag `X.Y.Z` on a commit of `main` whose `lint` run succeeded. The tag is the published chart version.
`chart/Chart.yaml` carries `CHART_VERSION` for both `version` and `appVersion`, and
`chart/compositiondefinition.yaml` carries it for `spec.chart.version`; `release-oci.yaml` stamps all of them
from the tag, so chart, composition definition and tag are one number. Nothing is hand-maintained.

## What a release does

`release-oci.yaml` calls the organisation's shared `release-oci` workflow:

1. `lint.yaml` must already have succeeded on the commit; a commit no lint run passed on is refused.
2. Before anything is pushed: the version must be a plain `X.Y.Z`, the `CHARTS_PUBLISH_TOKEN` secret must be
   present (its value is never printed), the chart's images are checked (`krateo.io/images` in `Chart.yaml`),
   and the index's own content checks run on the package.
3. The chart is pushed to `oci://ghcr.io/krateo-blueprints/charts/app-with-repo:<tag>` and then indexed on the
   `blueprints` channel from the bytes the registry holds. A published version is immutable.
4. A last job asserts the package is exactly `app-with-repo-<tag>.tgz` and declares that name and version.

A manual run (`workflow_dispatch`) is a dry run by default and needs `chart_version`.

## Changing the image

Change `image.digest` in `values.yaml`, the schema default, the digest in `Chart.yaml`'s `krateo.io/images`, and
the expected value in `chart/tests/render_test.yaml`. The `lint` workflow refuses an image that is not listed in
`krateo.io/images`, and a schema default that `values.yaml` does not apply.

## Changing what the chart creates

`krateo.io/creates` in `Chart.yaml` lists the kinds the chart renders. `hack/check_creates.py` renders-compares it in
`lint`, and fails by name on `declared, not rendered` and `rendered, not declared`.
