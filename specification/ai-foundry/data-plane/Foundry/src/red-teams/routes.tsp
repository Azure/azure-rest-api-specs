import "./models.tsp";

using TypeSpec.Http;

namespace Azure.AI.Projects;

alias RedTeamsPreviewHeader = WithRequiredFoundryPreviewHeader<FoundryFeaturesOptInKeys.red_teams_v1_preview>;

@route("redTeams")
@tag("Redteams")
interface RedTeams {
  /** Retrieves the specified redteam and its configuration. */
  #suppress "@azure-tools/typespec-foundry-core/flat-routes" "Back compat: Existing nested route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method RedTeams.getRedTeam; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We need explicit definition for header support"
  @summary("Get a redteam")
  get is FoundryResourceOperation<
    RedTeam,
    {
      ...RedTeamsPreviewHeader;
    },
    Azure.Core.Foundations.ResourceOkResponse<RedTeam>
  >;

  /** Returns the redteams available in the current project. */
  #suppress "@azure-tools/typespec-foundry-core/flat-routes" "Back compat: Existing nested route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/standard-pagination" "Back compat: Existing list operation; changing its paging parameters or response would break clients."
  #suppress "@azure-tools/typespec-foundry-core/use-data-plane-operation" "Back compat: Existing operation signature; adopting FoundryDataPlaneOperation would change its parameters or error response."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method RedTeams.listRedTeams; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "We need explicit definition for header support"
  @summary("List redteams")
  @Rest.listsResource(RedTeam)
  list is FoundryResourceList<
    RedTeam,
    RedTeamsPreviewHeader,
    Azure.Core.Page<RedTeam>
  >;

  /** Submits a new redteam run for execution with the provided configuration. */
  #suppress "@azure-tools/typespec-foundry-core/flat-routes" "Back compat: Existing nested route; changing the path would break clients."
  #suppress "@azure-tools/typespec-foundry-core/route-casing" "Back compat: Existing route; changing the path would break clients."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method RedTeams.createRedTeamRun; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations"
  @summary("Create a redteam run")
  @route("runs:run")
  @post
  create is FoundryDataPlaneOperation<
    {
      ...RedTeamsPreviewHeader;

      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      @doc("Redteam to be run")
      @body
      RedTeam: RedTeam;
    },
    ResourceCreatedResponse<RedTeam>
  >;
}
