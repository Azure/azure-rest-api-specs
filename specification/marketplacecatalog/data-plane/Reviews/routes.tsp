import "@typespec/rest";
import "@typespec/versioning";
import "./models.tsp";

using TypeSpec.Http;
using Azure.Core.Foundations;

namespace MarketplaceReviews;

// Shared parameters
alias ProductPath = {
  @doc("Unique product identifier. URL-encode it.")
  @path
  uniqueProductId: string;
};

alias ReviewPath = {
  @doc("Identifier of the review")
  @path
  reviewId: string;
};

alias SkipTokenParameter = {
  @doc("Continuation token. Omit for the first page. Follow nextLink rather than building this value.")
  @query
  skipToken?: string;
};

@doc("Reviews of a marketplace product")
interface ProductReviews {
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Custom route shape, not an Azure.Core resource operation"
  #suppress "@azure-tools/typespec-azure-core/use-standard-names" "Returning custom paginated object"
  @doc("Returns the published reviews for a product, newest first by default.")
  @list
  @get
  @route("/products/{uniqueProductId}/reviews")
  list(
    ...ProductPath,
    ...ApiVersionParameter,

    #suppress "@azure-tools/typespec-azure-core/no-query-explode" "The service accepts the repeated form source=a&source=b for multiple values"
    @doc("Storefront to filter by. Repeat the parameter for multiple values. Possible values are Marketplace, Teams and G2.")
    @query(#{ explode: true })
    source?: string[],

    @doc("Lowest rating to include, from 1 to 5")
    @minValue(1)
    @maxValue(5)
    @query
    fromStars?: int32,

    @doc("Highest rating to include, from 1 to 5")
    @minValue(1)
    @maxValue(5)
    @query
    toStars?: int32,

    @doc("Skip reviews that have no title")
    @query
    excludeEmptyTitles?: boolean,

    @doc("Skip reviews that have neither a title nor content")
    @query
    excludeEmptyReviews?: boolean,

    @doc("Field to sort by. Possible values are createdDateTime (default), rating and helpfulCount. Not case-sensitive.")
    @query
    sortBy?: string,

    @doc("Sort direction. Possible values are desc (default) and asc. Not case-sensitive.")
    @query
    sortOrder?: string,

    ...SkipTokenParameter,
  ): PagedReviewsResult | ReviewsErrorPayload;
}

@doc("Comments on a marketplace product review")
interface ProductReviewComments {
  #suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Custom route shape, not an Azure.Core resource operation"
  #suppress "@azure-tools/typespec-azure-core/use-standard-names" "Returning custom paginated object"
  @doc("Returns the comments on a review, oldest first.")
  @list
  @get
  @route("/products/{uniqueProductId}/reviews/{reviewId}/comments")
  list(
    ...ProductPath,
    ...ReviewPath,
    ...ApiVersionParameter,
    ...SkipTokenParameter,
  ): PagedCommentsResult | ReviewsErrorPayload;
}
