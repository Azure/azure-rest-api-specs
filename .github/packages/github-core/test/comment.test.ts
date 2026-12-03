import { describe, expect, it } from "vitest";
import {
  commentOrUpdate,
  createIssueCommentsCache,
  parseExistingComments,
} from "../src/comment.ts";
import { createMockCore, createMockGithub } from "./mocks.ts";

describe("commentOrUpdate and IssueCommentsCache", () => {
  it("matches exact HTML markers (both raw identifiers and pre-wrapped markers) and respects commentUser", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        {
          id: 1,
          body: "User spoof\n<!-- MyMarker -->",
          user: { login: "external-contributor", type: "User" },
        },
        {
          id: 2,
          body: "Plain mention of MyMarker without HTML marker",
          user: { login: "github-actions[bot]", type: "Bot" },
        },
        {
          id: 3,
          body: "Real bot comment\n<!-- MyMarker -->",
          user: { login: "github-actions[bot]", type: "Bot" },
        },
      ],
    });

    expect(
      parseExistingComments(
        [
          { id: 2, body: "Plain mention of MyMarker" },
          { id: 3, body: "Marked\n<!-- MyMarker -->" },
        ],
        "MyMarker",
      ),
    ).toEqual([3, "Marked\n<!-- MyMarker -->"]);

    expect(
      parseExistingComments(
        [{ id: 4, body: "Ready\n<!-- contributor-readiness -->" }],
        "<!-- contributor-readiness -->",
      ),
    ).toEqual([4, "Ready\n<!-- contributor-readiness -->"]);

    await commentOrUpdate(
      github,
      core,
      "Azure",
      "specs",
      42,
      "Updated bot body",
      "MyMarker",
      "github-actions[bot]",
    );

    expect(github.rest.issues.updateComment).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      comment_id: 3,
      body: "Updated bot body\n<!-- MyMarker -->",
    });
    expect(github.rest.issues.createComment).not.toHaveBeenCalled();
  });

  it("shares one paginated listComments fetch across onlyIfExists no-op, create, unchanged, and resolve", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    github.rest.issues.listComments.mockResolvedValue({ data: [] });
    github.rest.issues.createComment.mockResolvedValue({
      data: { id: 101, user: { login: "github-actions[bot]", type: "Bot" } },
    });

    const commentsCache = createIssueCommentsCache(github, "Azure", "specs", 42);

    // onlyIfExists does not create when absent.
    await commentOrUpdate(
      github,
      core,
      "Azure",
      "specs",
      42,
      "Resolved",
      "TestMarker",
      "github-actions[bot]",
      { commentsCache, onlyIfExists: true },
    );
    expect(github.rest.issues.createComment).not.toHaveBeenCalled();

    // Creates when absent and onlyIfExists is not set.
    await commentOrUpdate(
      github,
      core,
      "Azure",
      "specs",
      42,
      "Hello v1",
      "TestMarker",
      "github-actions[bot]",
      { commentsCache },
    );
    expect(github.rest.issues.createComment).toHaveBeenCalledTimes(1);

    // Unchanged body skips updateComment and reuses the cached comment list.
    await commentOrUpdate(
      github,
      core,
      "Azure",
      "specs",
      42,
      "Hello v1",
      "TestMarker",
      "github-actions[bot]",
      { commentsCache },
    );
    expect(github.rest.issues.updateComment).not.toHaveBeenCalled();

    // onlyIfExists updates the existing bot comment to resolved state.
    await commentOrUpdate(
      github,
      core,
      "Azure",
      "specs",
      42,
      "Resolved",
      "TestMarker",
      "github-actions[bot]",
      { commentsCache, onlyIfExists: true },
    );
    expect(github.rest.issues.updateComment).toHaveBeenCalledExactlyOnceWith({
      owner: "Azure",
      repo: "specs",
      comment_id: 101,
      body: "Resolved\n<!-- TestMarker -->",
    });
    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
  });
});
