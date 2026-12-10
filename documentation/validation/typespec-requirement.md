# Table of Contents
- [Overview](#overview)
- [Suppressions](#suppressions)
- [Renaming Specs](#renaming-specs)

# Overview
Check `TypeSpec Requirement` enforces the rule that all new API versions must be authored in TypeSpec (instead of hand-written Swagger). An API version is new if its directory does not exist in `main`. Changes to existing hand-written API versions are allowed, with a warning.

# Suppressions
This check **cannot be suppressed**. `TypeSpecRequirement` entries in `suppressions.yaml` are ignored. Convert the service to TypeSpec before adding a new API version; see https://aka.ms/azsdk/typespec.

# Renaming Specs
If a PR moves an existing API version to a new folder (for example, a folder-structure migration), Git must detect the files as renames. The relocated version must keep its version identifier and stay in the same specification area and API plane. Copies, or moves that change the version identifier, are treated as new API versions.
