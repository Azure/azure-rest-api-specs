# AzureComputeRecommenderClient

> see https://aka.ms/autorest

This is the AutoRest configuration file for AzureComputeRecommenderClient.

---

## Getting Started

To build the SDK for AzureComputeRecommenderClient, simply [Install AutoRest](https://aka.ms/autorest/install) and in this folder, run:

> `autorest`

To see additional help and options, run:

> `autorest --help`

---

## Configuration

### Basic Information

These are the global settings for the AzureComputeRecommenderClient API.

``` yaml !$(python) || !$(track2)
title: ComputeRecommenderResourceProviderClient
```

``` yaml
description: The Compute Recommender Resource Provider Client
openapi-type: arm
tag: package-2026-12-05

suppressions:
  - code: OperationsAPIImplementation
    reason: The operations API is defined in a separate file.
    from: RecommenderRP.json
  - code: PathForResourceAction
    reason: This is not a valid scenario for the diskInspection and spotPlacementRecommender API as API Path does not match ARM Lint check formatting, requesting to suppress due to approval from reviewer.
    from: RecommenderRP.json
    where: $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Compute/locations/{location}/placementScores/spot/generate"]
  - code: PathForNestedResource
    reason: This is not a valid scenario for the diskInspection and spotPlacementRecommender API as API Path does not match ARM Lint check formatting, requesting to suppress due to approval from reviewer.
    from: RecommenderRP.json
    where: $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Compute/locations/{location}/placementScores/spot"]
  - code: PathForResourceAction
    reason: The skuMixPlacementScores singleton resource uses a custom path structure matching the existing Recommender pattern.
    from: RecommenderRP.json
    where: $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Compute/locations/{location}/skuMixPlacementScores/recommendations/generate"]
  - code: PathForNestedResource
    reason: The skuMixPlacementScores singleton resource uses a custom path structure matching the existing Recommender pattern.
    from: RecommenderRP.json
    where: $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Compute/locations/{location}/skuMixPlacementScores/recommendations"]
  - code: PathForResourceAction
    reason: The computePlacementScore API uses a custom path structure matching the existing Recommender pattern.
    from: RecommenderRP.json
    where: $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Compute/locations/{location}/placementScores/regular/generate"]
  - code: PathForNestedResource
    reason: The computePlacementScore API uses a custom path structure matching the existing Recommender pattern.
    from: RecommenderRP.json
    where: $.paths["/subscriptions/{subscriptionId}/providers/Microsoft.Compute/locations/{location}/placementScores/regular"]
```

### Tag: package-2026-12-05

These settings apply only when `--tag=package-2026-12-05` is specified on the command line

``` yaml $(tag) == 'package-2026-12-05'
input-file:
- stable/2026-12-05/RecommenderRP.json
```

### Tag: package-2026-10-05-preview

These settings apply only when `--tag=package-2026-10-05-preview` is specified on the command line

``` yaml $(tag) == 'package-2026-10-05-preview'
input-file:
- preview/2026-10-05-preview/RecommenderRP.json
```

### Tag: package-2026-09-05-preview

These settings apply only when `--tag=package-2026-09-05-preview` is specified on the command line

``` yaml $(tag) == 'package-2026-09-05-preview'
input-file:
- preview/2026-09-05-preview/RecommenderRP.json
```

### Tag: package-2026-05-05-preview

These settings apply only when `--tag=package-2026-05-05-preview` is specified on the command line

``` yaml $(tag) == 'package-2026-05-05-preview'
input-file:
- preview/2026-05-05-preview/RecommenderRP.json
```

### Tag: package-2025-06-05

These settings apply only when `--tag=package-package-2025-06-05` is specified on the command line

``` yaml $(tag) == 'package-2025-06-05'
input-file:
- stable/2025-06-05/RecommenderRP.json
```
