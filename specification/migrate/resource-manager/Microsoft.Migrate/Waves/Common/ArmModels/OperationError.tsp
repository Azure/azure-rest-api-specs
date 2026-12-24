import "./OperationErrorMessageParameter.tsp";

using TypeSpec.Versioning;
using Azure.ResourceManager;

namespace Microsoft.Migrate;

@doc("Error reported while processing a resource.")
@added(ApiVersions.v2026_09_01_preview)
model OperationError {
  @doc("Error identifier.")
  id: int32;

  @doc("Error code.")
  code: string;

  @doc("Error severity.")
  severity: string;

  @doc("Summary of the error.")
  summaryMessage?: string;

  @doc("Detailed error message.")
  message: string;

  @doc("Resource operation that produced the error.")
  category?: string;

  @doc("UTC timestamp when the error occurred.")
  timestamp: utcDateTime;

  @doc("Possible causes of the error.")
  possibleCauses?: string;

  @doc("Recommended actions to resolve the error.")
  recommendedActions?: string;

  @doc("Parameters used to format the error message.")
  @identifiers(#["name"])
  messageParameters?: OperationErrorMessageParameter[];
}
