# Foundry Data Plane API

This folder contains the Foundry agents data-plane API specification and related files.

For SDK generation configuration and documentation, refer to this file and update as needed.

## Creating versions of an edge prompt agent

Use `POST /agents/{agent_name}/versions` with `definition.kind` set to `prompt`
and `definition.harness.type` set to `edge_maf`. When creating the first version
of a new agent, supply all three request headers to bind the agent to its target:

| Header                     | Value                                              |
| -------------------------- | -------------------------------------------------- |
| `x-ms-oai-backend-host`    | Cluster base URL                                   |
| `x-ms-oai-entra-client-id` | Application (client) ID of the cluster extension   |
| `x-ms-oai-entra-tenant-id` | Microsoft Entra tenant ID of the cluster extension |

These are request headers, not agent definition or response properties. Omit
them when [creating a later version](../../examples/v1/Agents_CreateAgentVersion_EdgeMafHarness.json);
the service reuses the saved target. Trying to change the bound cluster returns
`409 Conflict`. Supplying target headers for a version that does not use the
`edge_maf` harness returns `400 Bad Request`.

The edge example uses `local/maintenance-model` (`<connection-name>/<model-name>`).
The `local` Connection must already exist before creating this version.
