# Security CloudInventory

> see https://aka.ms/autorest

This is the AutoRest configuration file for Microsoft.Security CloudInventory.

---

## Getting Started

To build the SDK for Security CloudInventory, simply [Install AutoRest](https://aka.ms/autorest/install) and in this folder, run:

> `autorest`

To see additional help and options, run:

> `autorest --help`

---

## Configuration

### Basic Information

These are the global settings for the Security CloudInventory API.

``` yaml
title: SecurityCloudInventoryClient
description: API spec for Microsoft.Security (Microsoft Defender for Cloud) CloudInventory RP Lite resource type
openapi-type: arm
tag: package-2024-01-01
```

### Tag: package-2024-01-01

These settings apply only when `--tag=package-2024-01-01` is specified on the command line.

``` yaml $(tag) == 'package-2024-01-01'
input-file:
  - stable/2024-01-01/cloudInventory.json
```
