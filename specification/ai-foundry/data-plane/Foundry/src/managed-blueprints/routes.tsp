import "../common/models.tsp";
import "./models.tsp";

using Azure.Core;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Azure.AI.Projects;

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
@removed(Versions.v1)
interface ManagedAgentIdentityBlueprints {
  /**
   * Creates or updates a managed agent identity blueprint.
   */
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  @summary("Create or update a blueprint")
  @put
  @route("/managedAgentIdentityBlueprints/{blueprint_name}")
  createOrUpdateManagedAgentIdentityBlueprint is FoundryDataPlaneOperation<
    {
      /** The name of the managed agent identity blueprint to create. */
      @path blueprint_name: string;

      ...CreateOrUpdateManagedAgentIdentityBlueprintRequest;
    },
    ManagedAgentIdentityBlueprint
  >;

  /**
   * Retrieves a managed agent identity blueprint by name.
   */
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  @summary("Get a blueprint")
  @get
  @route("/managedAgentIdentityBlueprints/{blueprint_name}")
  getManagedAgentIdentityBlueprint is FoundryDataPlaneOperation<
    {
      /** The name of the managed agent identity blueprint to retrieve. */
      @path blueprint_name: string;
    },
    ManagedAgentIdentityBlueprint
  >;

  /**
   * Deletes a managed agent identity blueprint by name.
   */
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  @summary("Delete a blueprint")
  @delete
  @route("/managedAgentIdentityBlueprints/{blueprint_name}")
  deleteManagedAgentIdentityBlueprint is FoundryDataPlaneOperation<
    {
      /** The name of the managed agent identity blueprint to delete. */
      @path blueprint_name: string;
    },
    Http.NoContentResponse
  >;

  /**
   * Lists all managed agent identity blueprints.
   */
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  @summary("List blueprints")
  @get
  @route("/managedAgentIdentityBlueprints")
  listManagedAgentIdentityBlueprints is FoundryDataPlaneOperation<
    {
      ...PageOrderQueryParameter;
      ...PageLimitQueryParameter;
    },
    Foundations.CustomPage<ManagedAgentIdentityBlueprint>
  >;
}
