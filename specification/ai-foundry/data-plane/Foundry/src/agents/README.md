# Foundry Data Plane API

This folder contains the Foundry agents data-plane API specification and related files.

For SDK generation configuration and documentation, refer to this file and update as needed.

## Creating versions of an edge prompt agent

Use `POST /agents/{agent_name}/versions` with `definition.kind` set to `prompt`
and `definition.harness.type` set to `edge_maf`. Supply the same three target
headers each time you create an edge version, including the first:

| Header                     | Value                                              |
| -------------------------- | -------------------------------------------------- |
| `x-ms-oai-backend-host`    | Cluster base URL                                   |
| `x-ms-oai-entra-client-id` | Application (client) ID of the cluster extension   |
| `x-ms-oai-entra-tenant-id` | Microsoft Entra tenant ID of the cluster extension |

These are request headers, not agent definition or response properties.
Agents in the same project that use the same registered cluster URL and
extension tenant and client IDs share one stable `target.id`. Each new agent
supplies those three headers, not `target.id`; no new ID is assigned per agent.
Trying to change the bound cluster returns
`409 Conflict`. Supplying target headers for a version that does not use the
`edge_maf` harness returns `400 Bad Request`.

The [version-create example](../../examples/v1/Agents_CreateAgentVersion_EdgeMafHarness.json)
uses `local/maintenance-model` (`<connection-name>/<model-name>`).
The `local` Connection must already exist before creating this version.

## Reading an agent's edge target

`GET /agents/{agent_name}` and `GET /agents` do not require target headers.
An agent with a bound edge target visible to the caller in this project can
return `"target": {"id": "equipment-site"}`. The ID is a stable identifier,
not proof of access. The response omits `target` for non-edge agents, unbound
agents, and targets the caller cannot see. It never returns the target's host,
extension client ID, tenant ID, or credentials in this reference.

`target` is a read-only property of the agent resource, not part of an agent
definition, agent version, or invocation.
