import "@typespec/rest";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "./models.tsp";
import "./routes.tsp";

using TypeSpec.Http;
using TypeSpec.Versioning;

@doc("Microsoft Marketplace Ratings and Reviews APIs")
@service(#{ title: "Reviews" })
@server("https://catalogapi.azure.com")
@versioned(MarketplaceReviews.Versions)
@useAuth(ReviewsApiKey)
namespace MarketplaceReviews;

@doc("The currently supported API versions for the Microsoft Marketplace Ratings and Reviews APIs.")
enum Versions {
  @doc("The 2025-05-01 service API version")
  `2025-05-01`,
}
