import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/rest";
import "@typespec/http";
import "@typespec/openapi";
import "./scenarioConfiguration.models.tsp";
import "./scenarioRun.models.tsp";
import "./scenarioRun.tsp";
import "./common.models.tsp";
import "./lro-helpers.tsp";
import "./put-preconditions.tsp";

using Azure.ResourceManager;
using Azure.Core;
using Azure.Core.Traits;
using TypeSpec.Versioning;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.OpenAPI;

namespace Microsoft.Chaos;

@added(Microsoft.Chaos.Versions.v2026_05_01_preview)
@armResourceOperations
interface ScenarioConfigurations {
  /**
   * Get a scenario definition.
   */
  get is ArmResourceRead<ScenarioConfiguration>;

  /**
   * Create or update a scenario definition.
   */
  createOrUpdate is ArmResourceCreateOrReplaceAsync<
    ScenarioConfiguration,
    Parameters = PutPreconditionHeaders
  >;

  /**
   * Delete a scenario definition.
   */
  delete is ArmResourceDeleteWithoutOkAsync<ScenarioConfiguration>;

  /**
   * Get a list of scenario definitions.
   */
  listAll is ArmResourceListByParent<
    ScenarioConfiguration,
    Response = ScenarioConfigurationListResult
  >;

  /**
   * Execute the scenario execution with the given scenario configuration.
   */
  execute is ArmResourceActionNoContentAsyncWithLocationResult<
    ScenarioConfiguration,
    void,
    ScenarioRun
  >;

  /**
   * Cancel the currently running scenario execution.
   */
  @removed(Microsoft.Chaos.Versions.v2026_05_01_preview)
  cancel is ArmResourceActionNoContentAsyncWithLocationResult<
    ScenarioConfiguration,
    void,
    Azure.ResourceManager.Foundations.OperationStatusResult
  >;

  /**
   * Validate the given scenario configuration.
   */
  @removed(Microsoft.Chaos.Versions.v2027_01_01_preview)
  @renamedFrom(Microsoft.Chaos.Versions.v2027_01_01_preview, "validate")
  @sharedRoute
  @action("validate")
  validateLegacy is ArmResourceActionNoContentAsyncWithLocationResult<
    ScenarioConfiguration,
    void,
    LegacyValidation
  >;

  /**
   * Starts validation of the scenario configuration. The initial 202 has no body. Poll the operation-bound Location URL, which is distinct from the retained validation resource, until completion. A completed validation returns the typed result, including RequiresAttention and NoResolvedResources verdicts with their details. If processing fails or is canceled after admission, polling returns an Azure error whose target identifies the retained validation resource when available; the initial request returns an error only when it is rejected before a validation is admitted. Ordinary validation reads return the current resource while retained; the latest alias does not identify the validation started by a particular request.
   */
  @added(Microsoft.Chaos.Versions.v2027_01_01_preview)
  @sharedRoute
  @action("validate")
  validate is ArmResourceActionNoContentAsyncWithLocationResult<
    ScenarioConfiguration,
    void,
    Validation
  >;

  /**
   * Fixes resource permissions for the given scenario configuration.
   */
  fixResourcePermissions is ArmResourceActionNoContentAsyncWithLocationResult<
    ScenarioConfiguration,
    FixResourcePermissionsRequest,
    PermissionsFix
  >;
}

/**
 * Ordinary reads of retained scenario-configuration validations, separate from LRO polling.
 */
@added(Microsoft.Chaos.Versions.v2027_01_01_preview)
@armResourceOperations
interface ScenarioConfigurationValidations {
  /**
   * Gets a retained validation by its ID, or uses latest to select the most recently durably admitted validation for the scenario configuration. Returns 200 with the current representation while processing or after completion. Returns 404 if no qualifying retained result exists. The latest alias can change when another validation is admitted and does not identify the validation started by a particular request. This is not an LRO polling endpoint.
   */
  get is ArmResourceRead<Validation>;

  /**
   * Lists retained validations for the scenario configuration. Each result has its canonical ID; latest is an alias and is not a separate collection entry. This operation does not extend result retention.
   */
  list is ArmResourceListByParent<
    Validation,
    Parameters = {
      /** Opaque continuation token supplied by the returned nextLink. */
      @query("continuationToken")
      continuationToken?: string;
    }
  >;
}

@@doc(
  Validation.name,
  "The service-generated validation result ID. Use latest in the request path for the most recently durably admitted validation; responses contain the canonical result ID."
);

@@minLength(ScenarioConfiguration.name, 1);
@@doc(ScenarioConfiguration.name, "Name of the scenario definition.");
@@doc(
  ScenarioConfiguration.properties,
  "The properties of scenario definition."
);
