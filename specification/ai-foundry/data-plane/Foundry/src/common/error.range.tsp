import "@typespec/http";

using TypeSpec.Http;

/** Error response for Azure range errors. */
alias AzureRangeErrorResponse<ErrorResponseParameter = Azure.Core.Foundations.ErrorResponse> =
  | {
      ...ErrorResponseParameter;

      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      #suppress "@azure-tools/typespec-foundry-core/document-numeric-range" "Documentation predates this rule; state the bounds when this property is next revised."
      @maxValue(499)
      @minValue(400)
      @statusCode
      statusCode: int32;
    }
  | {
      ...ErrorResponseParameter;

      #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
      #suppress "@azure-tools/typespec-foundry-core/document-numeric-range" "Documentation predates this rule; state the bounds when this property is next revised."
      @maxValue(599)
      @minValue(500)
      @statusCode
      statusCode: int32;
    };
