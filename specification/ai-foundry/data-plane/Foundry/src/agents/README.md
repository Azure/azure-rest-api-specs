# Foundry Data Plane API

This folder contains the Foundry agents data-plane API specification and related files.

For SDK generation configuration and documentation, refer to this file and update as needed.

## Creating versions of an edge prompt agent

For `POST /agents` and `POST /agents/{agent_name}/versions`, set
`definition.kind` to `prompt` and `definition.harness.type` to `edge_maf`.
Set `extension_id` **beside** `definition` in the JSON body to the full Azure
resource ID of the Agents and Tools extension installed on the target
Arc-enabled cluster, not the model inference extension.
Supply the same ID for each version, including the first. Changing it returns
`409 Conflict`. Omit `extension_id` for all other agents.

The Foundry account's managed identity needs access to the extension. The
service resolves routing information from the connected cluster; callers do
not supply a cluster URL, tenant ID, or application client ID.

The [version-create example](../../examples/v1/Agents_CreateAgentVersion_EdgeMafHarness.json)
uses `local/maintenance-model` (`<connection-name>/<model-name>`).
The `local` Connection must already exist before creating this version.

## Reading an agent's edge target

`GET /agents/{agent_name}` and `GET /agents` need no target input. For a bound
edge agent whose target is visible to the caller, `target.id` is the same
extension ARM ID supplied at creation. Agents targeting the same extension
share this ID; it is not proof of access. The response omits `target` for
non-edge agents, unbound agents, and targets the caller cannot see.

`target` is a read-only property of the agent resource, not part of an agent
definition, agent version, or invocation.
