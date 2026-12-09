import "@azure-tools/typespec-foundry-core";

/** Error response for Azure range errors. */
alias AzureRangeErrorResponse<ErrorResponseParameter = Azure.Core.Foundations.ErrorResponse> = Microsoft.Foundry.Core.AzureRangeErrorResponse<ErrorResponseParameter>;
