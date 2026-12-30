import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./AutomationAccount.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Automation;

/**
 * Definition of a DscNode
 */
#suppress "@azure-tools/typespec-azure-resource-manager/resource-missing-list" "Back compat: Published DscNode resource does not expose the standard ARM LIST operation."
@parentResource(AutomationAccount)
model DscNode is Azure.ResourceManager.ProxyResource<DscNodeProperties> {
  ...ResourceNameParameter<
    Resource = DscNode,
    KeyName = "nodeId",
    SegmentName = "nodes",
    NamePattern = ""
  >;
}

@armResourceOperations(#{ omitTags: true })
interface DscNodes {
  /**
   * Retrieve the dsc node identified by node id.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("DscNode")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodeoperations")
  get is ArmResourceRead<DscNode>;

  /**
   * Update the dsc node.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("DscNode")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodeoperations")
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<DscNode, PatchModel = DscNodeUpdateParameters>;

  /**
   * Delete the dsc node identified by node id.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-delete-operation-response-codes" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("DscNode")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodeoperations")
  delete is ArmResourceDeleteSync<DscNode, Response = ArmDeletedResponse>;

  /**
   * Retrieve a list of dsc nodes.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("DscNode")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodeoperations")
  listByAutomationAccount is ArmResourceListByParent<
    DscNode,
    Parameters = {
      /**
       * The filter to apply on the operation.
       */
      @query("$filter")
      $filter?: string;

      /**
       * The number of rows to skip.
       */
      @query("$skip")
      $skip?: int32;

      /**
       * The number of rows to take.
       */
      @query("$top")
      $top?: int32;

      /**
       * Return total rows.
       */
      @query("$inlinecount")
      $inlinecount?: string;
    },
    Response = ArmResponse<DscNodeListResult>
  >;

  /**
   * Retrieve the Dsc node report list by node id.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NodeReports")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodereportoperations")
  @list
  @get
  @action("reports")
  listByNode is ArmResourceActionSync<
    DscNode,
    void,
    ArmResponse<DscNodeReportListResult>,
    Parameters = {
      /**
       * The filter to apply on the operation.
       */
      @query("$filter")
      $filter?: string;
    }
  >;

  /**
   * Retrieve the Dsc node report data by node id and report id.
   */
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "Preserve the existing resource response contract for backward compatibility."
  #suppress "@azure-tools/typespec-azure-resource-manager/no-resource-name-conflict" "Back compat: Preserve the existing logical resource name to avoid changing generated SDK resource and collection names."
  @tag("NodeReports")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodereportoperations")
  @get
  nodeReportsGet is ArmResourceRead<
    DscNode,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<DscNode>,
    Response = ArmResponse<DscNodeReport>,
    Parameters = {
      /**
       * The report id.
       */
      @path
      @segment("reports")
      reportId: string;
    }
  >;

  /**
   * Retrieve the Dsc node reports by node id and report id.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/list-response-envelope" "Back compat: Published ARM list operation uses legacy response envelope."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @tag("NodeReports")
  @OpenAPI.externalDocs("http://aka.ms/azureautomationsdk/dscnodereportoperations")
  @get
  @action("content")
  getContent is ArmResourceRead<
    DscNode,
    BaseParameters = Azure.ResourceManager.Foundations.DefaultBaseParameters<DscNode>,
    Response = {
      @header("Content-Type")
      contentType: "text/plain";

      @bodyRoot
      body: string;
    },
    Parameters = {
      /**
       * The report id.
       */
      @path
      @segment("reports")
      reportId: string;
    }
  >;
}

@@doc(DscNode.name, "The node id.");
@@doc(DscNode.properties, "The properties of a DscNode.");
@@doc(
  DscNodes.update::parameters.properties,
  "Parameters supplied to the update dsc node."
);
