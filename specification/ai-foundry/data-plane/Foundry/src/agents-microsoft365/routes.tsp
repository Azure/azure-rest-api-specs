import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "./models.tsp";

using TypeSpec.Http;

namespace Azure.AI.Projects;

/**
 * Operations for publishing a Foundry agent to Microsoft 365 / Microsoft Teams.
 *
 * These operations generate and publish a Microsoft Teams app for an existing Foundry agent. The
 * agent is identified by `agent_name` in the route and resolved server-side; the caller must have
 * write access to the agent's workspace.
 */
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
@tag("Agent Microsoft 365 Publishing")
interface Microsoft365Publishing {
  /**
   * Publishes a Foundry agent to Microsoft 365 / Microsoft Teams and returns the published title and
   * Teams app ids.
   */
  #suppress "@azure-tools/typespec-foundry-core/action-separator" "Back compat: Existing route uses a path segment for this action; changing it would break clients."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.publishAgentToMicrosoft365; renaming it would change the client API."
  @summary("Publish an agent to Microsoft 365")
  @post
  @route("/agents/{agent_name}/microsoft365/publish")
  publishAgentToMicrosoft365 is FoundryDataPlaneOperation<
    {
      /** The name of the agent to publish. */
      @path agent_name: string;

      ...Microsoft365PublishRequest;
    },
    Microsoft365PublishResponse
  >;

  /**
   * Unpublishes a Foundry agent from Microsoft 365 / Microsoft Teams.
   *
   * Tenant-scoped agent unpublishing is not supported. Requests to unpublish a Tenant publication fail with
   * `400 Bad Request` and root error code `TenantScopedAgentUnpublishingNotSupported`.
   * The caller must be authorized to unpublish the agent in its Foundry project.
   * Authorization to the Foundry agent and authorization to remove the Microsoft 365 title are separate checks.
   * In legacy delegated-user cleanup flows, if the published title is owned by a delegated publisher, the caller must
   * also be authorized to remove that title. This is a conditional legacy ownership requirement, not a universal
   * requirement for all unpublish operations.
   */
  #suppress "@azure-tools/typespec-foundry-core/action-separator" "Back compat: Existing /unpublish route; changing the path would break clients."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Agents.unpublishAgentFromMicrosoft365; renaming it would change the client API."
  @summary("Unpublish an agent from Microsoft 365")
  @post
  @route("/agents/{agent_name}/microsoft365/unpublish")
  unpublishAgentFromMicrosoft365 is FoundryDataPlaneOperation<
    {
      /** The name of the agent to unpublish. */
      @path agent_name: string;
    },
    NoContentResponse
  >;

  /**
   * Generates the Microsoft Teams app package (zip) for a Foundry agent from the supplied publish
   * request, without publishing it. Returns the app package as `application/zip`.
   */
  #suppress "@azure-tools/typespec-azure-core/byos" "The app package is generated and returned inline, not stored."
  @summary("Generate a Microsoft 365 app package")
  @post
  @route("/agents/{agent_name}/microsoft365/zip")
  getMicrosoft365AppPackage is FoundryDataPlaneOperation<
    {
      /** The name of the agent to generate the app package for. */
      @path agent_name: string;

      ...Microsoft365PublishRequest;
    },
    Microsoft365AppPackageResponse
  >;

  /**
   * Returns default and previously-published values used to pre-populate a Microsoft 365 publish
   * request for a Foundry agent.
   */
  @summary("Get Microsoft 365 publish defaults")
  @get
  @route("/agents/{agent_name}/microsoft365/publishdefaults")
  getMicrosoft365PublishDefaults is FoundryDataPlaneOperation<
    {
      /** The name of the agent to get publish defaults for. */
      @path agent_name: string;

      /**
       * When true, returns defaults for publishing the agent as an autopilot (digital worker) agent.
       */
      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      #suppress "@azure-tools/typespec-foundry-core/document-service-default" "Documentation predates this rule; document the service default when this property is next revised."
      @query publishAsDigitalWorker?: boolean = false;
    },
    Microsoft365PublishDefaults
  >;
}
