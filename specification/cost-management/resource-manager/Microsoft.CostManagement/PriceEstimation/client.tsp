import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

// Avoid a C# type/namespace collision with the PriceEstimation package namespace.
@@clientName(
  Microsoft.CostManagement.PriceEstimation,
  "PriceEstimationOperations",
  "csharp"
);

@@clientName(
  Microsoft.CostManagement.EstimateAppliedValue,
  "PriceEstimateAppliedValue",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateArrayValue,
  "PriceEstimateArrayValue",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateBooleanValue,
  "PriceEstimateBooleanValue",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateComponentResult,
  "PriceEstimateComponentResult",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateContent,
  "PriceEstimateContent",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateDiagnostic,
  "PriceEstimateDiagnostic",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateEffectiveConfiguration,
  "PriceEstimateEffectiveConfiguration",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateNamedValue,
  "PriceEstimateNamedValue",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateNumberValue,
  "PriceEstimateNumberValue",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateObjectValue,
  "PriceEstimateObjectValue",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateResourceInput,
  "PriceEstimateResourceInput",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateResourceResult,
  "PriceEstimateResourceResult",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateResult,
  "PriceEstimateResult",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateStringValue,
  "PriceEstimateStringValue",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateTotals,
  "PriceEstimateTotals",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateValue,
  "PriceEstimateValue",
  "csharp"
);

@@clientName(
  Microsoft.CostManagement.EstimateBooleanValue.value,
  "IsTrue",
  "csharp"
);
@@clientName(
  Microsoft.CostManagement.EstimateResult.pricingAsOf,
  "PricingEffectiveOn",
  "csharp"
);
@@alternateType(
  Microsoft.CostManagement.EstimateResourceInput.resourceType,
  Azure.Core.armResourceType,
  "csharp"
);
@@alternateType(
  Microsoft.CostManagement.EstimateEffectiveConfiguration.resourceType,
  Azure.Core.armResourceType,
  "csharp"
);

// Hide the LRO polling GET endpoint; callers poll or rehydrate via estimatePrices.
@@access(
  Microsoft.CostManagement.PriceEstimation.getEstimatePricesOperationResult,
  Access.internal
);

@@clientName(
  Microsoft.CostManagement,
  "CostManagementPriceEstimationMgmtClient",
  "python"
);

@@clientName(
  Microsoft.CostManagement,
  "CostManagementPriceEstimationManagementClient",
  "javascript"
);

// estimatePrices polls this GET through its Location header; Java must not expose it as an LRO initiator.
@@scope(
  Microsoft.CostManagement.PriceEstimation.getEstimatePricesOperationResult,
  "!java"
);
@@clientName(
  Microsoft.CostManagement.EstimateValueKind,
  "PriceEstimateValueKind",
  "csharp"
);
