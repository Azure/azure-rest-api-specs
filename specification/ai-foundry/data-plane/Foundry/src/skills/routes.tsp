import "../common/models.tsp";
import "../common/servicepatterns.tsp";
import "./models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

#suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
@tag("Skills")
interface Skills {
  /**
   * Retrieves the specified skill and its current configuration.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.getSkill; renaming it would change the client API."
  @summary("Retrieve a skill")
  @get
  @route("/skills/{name}")
  getSkill is FoundryDataPlaneOperation<GetSkillRequest, Skill>;

  /**
   * Returns the skills available in the current project.
   */
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listSkills response contract for backward compatibility."
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.listSkills; renaming it would change the client API."
  @summary("List skills")
  @route("/skills")
  @list
  listSkills is FoundryDataPlaneOperation<
    ListSkillsRequest,
    AgentsPagedResult<Skill>
  >;

  /**
   * Modifies the specified skill's configuration.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.updateSkill; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
  @summary("Update a skill")
  @operationId("updateSkill")
  @post
  @route("/skills/{name}")
  updateSkill is FoundryDataPlaneOperation<UpdateSkillRequest, Skill>;

  /**
   * Removes the specified skill and its associated versions.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.deleteSkill and Skills.internalDeleteSkill; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Type kept for backward compatibility"
  @summary("Delete a skill")
  @delete
  @route("/skills/{name}")
  deleteSkill is FoundryDataPlaneOperation<
    DeleteSkillRequest,
    DeleteSkillResponse
  >;

  // ── Versioned Skill Operations ────────────────────────

  /**
   * Creates a new version of a skill. If the skill does not exist, it will be created.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.createSkillVersion; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
  @summary("Create a new version of a skill")
  @operationId("createSkillVersion")
  @post
  @route("/skills/{name}/versions")
  @sharedRoute
  @extension("x-ms-summary-override", "Create a new version of a skill")
  @extension(
    "x-ms-description-override",
    "Creates a new version of a skill. If the skill does not exist, it will be created."
  )
  createSkillVersion is FoundryDataPlaneOperation<
    CreateSkillVersionRequest,
    SkillVersion
  >;

  /**
   * Creates a new version of a skill from uploaded files via multipart form data.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.createSkillVersionFromFiles; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
  #suppress "@azure-tools/typespec-azure-core/byos" "Skill file upload uses multipart form data"
  @summary("Create a skill version from uploaded files")
  @operationId("createSkillVersionFromFiles")
  @post
  @route("/skills/{name}/versions")
  @sharedRoute
  createSkillVersionFromFiles is FoundryDataPlaneOperation<
    {
      @doc("The name of the skill.")
      @path
      name: SkillName;

      /** The content type of the request body. */
      @header contentType: "multipart/form-data";

      /** The multipart request content. */
      @multipartBody content: CreateSkillVersionFromFilesBody;
    },
    SkillVersion
  >;

  /**
   * Returns the available versions for the specified skill.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.listSkillVersions; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
  #suppress "@azure-tools/typespec-azure-core/no-unnamed-types" "Preserve the existing listSkillVersions response contract for backward compatibility."
  @summary("List skill versions")
  @operationId("listSkillVersions")
  @get
  @list
  @route("/skills/{name}/versions")
  listSkillVersions is FoundryDataPlaneOperation<
    ListSkillVersionsRequest,
    AgentsPagedResult<SkillVersion>
  >;

  /**
   * Retrieves the specified version of a skill by name and version identifier.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.getSkillVersion; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
  @summary("Retrieve a specific version of a skill")
  @operationId("getSkillVersion")
  @get
  @route("/skills/{name}/versions/{version}")
  getSkillVersion is FoundryDataPlaneOperation<
    GetSkillVersionRequest,
    SkillVersion
  >;

  /**
   * Downloads the zip content for the default version of a skill.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.getSkillContent; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
  @summary("Download the zip content for the default version of a skill")
  @operationId("getSkillContent")
  @get
  @route("/skills/{name}/content")
  getSkillContent is FoundryDataPlaneOperation<
    GetSkillContentRequest,
    DownloadSkillResponse
  >;

  /**
   * Downloads the zip content for a specific version of a skill.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.getSkillVersionContent; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
  @summary("Download the zip content for a specific version of a skill")
  @operationId("getSkillVersionContent")
  @get
  @route("/skills/{name}/versions/{version}/content")
  getSkillVersionContent is FoundryDataPlaneOperation<
    GetSkillVersionContentRequest,
    DownloadSkillResponse
  >;

  /**
   * Removes the specified version of a skill.
   */
  #suppress "@azure-tools/typespec-client-generator-core/no-repeated-client-name" "Back compat: Preserve the existing SDK method Skills.deleteSkillVersion and Skills.internalDeleteSkillVersion; renaming it would change the client API."
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" ""
  @summary("Delete a specific version of a skill")
  @operationId("deleteSkillVersion")
  @delete
  @route("/skills/{name}/versions/{version}")
  deleteSkillVersion is FoundryDataPlaneOperation<
    DeleteSkillVersionRequest,
    DeleteSkillVersionResponse
  >;
}
