import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "../Common/main.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using Common;

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
namespace SecuritySolutionsAPI;

#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published DiscoveredSecuritySolution resource does not expose the standard ARM LIST operation."
@parentResource(ArmLocationResource)
model DiscoveredSecuritySolution is Azure.ResourceManager.ProxyResource<
  DiscoveredSecuritySolutionProperties,
  false
> {
  ...ResourceNameParameter<
    Resource = DiscoveredSecuritySolution,
    KeyName = "discoveredSecuritySolutionName",
    SegmentName = "discoveredSecuritySolutions",
    NamePattern = ""
  >;

  /**
   * Location where the resource is stored
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @visibility(Lifecycle.Read)
  location: string;
}

#suppress "@azure-tools/typespec-azure-resource-manager/tracked-resource-required-operations" "Back compat: Published DiscoveredSecuritySolution tracked resource does not expose a PATCH/PUT operation."
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
@tag("DiscoveredSecuritySolutions")
interface DiscoveredSecuritySolutions {
  /**
   * Gets a specific discovered Security Solution.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  get is ArmResourceRead<DiscoveredSecuritySolution, Error = CloudError>;

  /**
   * Gets a list of discovered Security Solutions for the subscription and location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  listByHomeRegion is Azure.ResourceManager.Extension.ListByTarget<
    Azure.ResourceManager.Extension.Subscription,
    DiscoveredSecuritySolution,
    Response = ArmResponse<DiscoveredSecuritySolutionList>,
    Error = CloudError
  >;
}

@@doc(
  DiscoveredSecuritySolution.name,
  "Name of a discovered security solution."
);
@@doc(DiscoveredSecuritySolution.properties, "");
