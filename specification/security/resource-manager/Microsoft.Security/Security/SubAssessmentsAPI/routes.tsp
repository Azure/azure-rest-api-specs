// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "../Common/main.tsp";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;
using Common;

namespace SubAssessmentsAPI;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
interface SubAssessmentsOperationGroup {
  /**
   * Get security sub-assessments on all your scanned resources inside a subscription scope
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation SubAssessmentsAPI.SubAssessmentsOperationGroup.listAll and its existing wire contract while ARM resource operation registration is migrated."
  #suppress "@azure-tools/typespec-azure-resource-manager/use-standard-error" "Back compat: The published operation uses CloudError for its error response."
  @tag("SubAssessments")
  @autoRoute
  @get
  @list
  @action("subAssessments")
  listAll is ArmProviderActionSync<
    Response = SecuritySubAssessmentList,
    Scope = ExtensionActionScope,
    Error = CloudError
  >;
}
