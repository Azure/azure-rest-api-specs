import "@typespec/rest";
import "@azure-tools/typespec-azure-core";

using TypeSpec.Http;
using TypeSpec.Rest;

namespace MarketplaceReviews;

// Auth
@doc("Use the key provided by the Marketplace Catalog Team as a parameter provided in the header. Details on obtaining the key can be found at https://aka.ms/DiscoveryAPI/keys")
model ReviewsApiKey is ApiKeyAuth<ApiKeyLocation.header, "X-API-Key">;

// Errors
@doc("Error payload returned by the Marketplace Ratings and Reviews APIs")
@error
model ReviewsErrorPayload {
  @doc("The error details object")
  error: ReviewsErrorDetails;
}

@doc("Error details returned in ReviewsErrorPayload")
model ReviewsErrorDetails {
  @doc("The error code")
  code: string;

  @doc("The error message")
  message: string;
}

// Paged results
@doc("A page of reviews")
model PagedReviewsResult {
  @pageItems
  @doc("The reviews in the current page")
  value: ReviewDto[];

  @doc("Total number of reviews matching the request, across all pages")
  count: int32;

  @nextLink
  @doc("Link to the next page of results, if available. The link already carries the original filters, sort order and continuation token.")
  nextLink?: url;
}

@doc("A page of review comments")
model PagedCommentsResult {
  @pageItems
  @doc("The comments in the current page")
  value: ReviewCommentDto[];

  @doc("Number of comments matching the request")
  count: int32;

  @nextLink
  @doc("Link to the next page of results, if available")
  nextLink?: url;
}

// Output models
@doc("A review of a marketplace product")
model ReviewDto {
  @doc("Unique identifier of the review")
  id: string;

  @doc("Unique identifier of the reviewed product")
  uniqueProductId: string;

  @doc("The storefront the review was written from. Possible values are Marketplace, Teams and G2.")
  source: string;

  @doc("Display name of the reviewer. Empty when the review is anonymous.")
  reviewerName?: string;

  @doc("Whether the review is published without the reviewer's name")
  isAnonymous: boolean;

  @doc("Whether the reviewer consented to share their email with the publisher")
  sendEmailConsent: boolean;

  @doc("The publisher's reply to the review, if any")
  isvReply?: IsvReplyDto;

  @doc("Star rating, from 1 to 5")
  @minValue(1)
  @maxValue(5)
  rating: int32;

  @doc("Review title")
  title?: string;

  @doc("Review text")
  content?: string;

  @doc("Answers to the structured questions that accompany the review")
  questionAnswerContent: QuestionAnswerDto[];

  @doc("When the review was created")
  createdDateTime: utcDateTime;

  @doc("When the review was last modified")
  lastModifiedDateTime: utcDateTime;

  @doc("Number of comments on the review")
  commentsCount: int32;

  @doc("Number of users that marked the review as helpful")
  helpfulCount: int32;

  @doc("Link to the review on the external site. Present only for reviews imported from an external source.")
  externalReviewUrl?: url;

  @doc("Reference to the product on the external site. Present only for reviews imported from an external source.")
  externalProductReference?: string;
}

@doc("The publisher's reply to a review")
model IsvReplyDto {
  @doc("Reply text")
  content: string;

  @doc("When the reply was posted")
  repliedDateTime: utcDateTime;

  @doc("When the notification mail for the reply was sent")
  mailSentDateTime?: utcDateTime;
}

@doc("An answer to a structured review question")
model QuestionAnswerDto {
  @doc("The question")
  question: string;

  @doc("The answer")
  answer: string;
}

@doc("A comment on a review")
model ReviewCommentDto {
  @doc("Unique identifier of the comment")
  id: string;

  @doc("Identifier of the review the comment belongs to")
  reviewId: string;

  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The service returns null for deleted comments"
  @doc("Comment text. Null for deleted comments.")
  content: string | null;

  #suppress "@azure-tools/typespec-azure-core/no-nullable" "The service returns null for deleted comments"
  @doc("Display name of the commenter. Null for deleted comments.")
  commenterName?: string | null;

  @doc("Whether the comment has been deleted")
  isDeleted: boolean;

  @doc("When the comment was created")
  createdDateTime: utcDateTime;

  @doc("When the comment was last modified")
  lastModifiedDateTime: utcDateTime;
}
