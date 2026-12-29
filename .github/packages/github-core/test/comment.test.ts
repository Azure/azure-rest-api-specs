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

  it("deduplicates concurrent get() calls and retries after a failed fetch", async () => {
    const github = createMockGithub();
    const commentsCache = createIssueCommentsCache(github, "Azure", "specs", 42);

    // First attempt fails; pending promise is cleared so a retry can succeed.
    github.rest.issues.listComments.mockRejectedValueOnce(new Error("transient failure"));
    await expect(commentsCache.get()).rejects.toThrow("transient failure");

    // Concurrent calls share a single in-flight fetch and return the same mutable array.
    let resolveFetch!: (value: { data: Array<{ id: number; body: string }> }) => void;
    github.rest.issues.listComments.mockImplementationOnce(
      () =>
        new Promise((resolve) => {
          resolveFetch = resolve;
        }),
    );

    const first = commentsCache.get();
    const second = commentsCache.get();
    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(2);

    resolveFetch({ data: [{ id: 1, body: "Existing\n<!-- TestMarker -->" }] });
    const [firstComments, secondComments] = await Promise.all([first, second]);
    expect(firstComments).toBe(secondComments);
    expect(firstComments).toEqual([{ id: 1, body: "Existing\n<!-- TestMarker -->" }]);

    // Subsequent calls reuse the cached array without another fetch.
    commentsCache.recordCreated({ id: 2, body: "Created\n<!-- OtherMarker -->" });
    expect(await commentsCache.get()).toHaveLength(2);
    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(2);
  });

  it("removes a deleted comment from shared readers without refetching", async () => {
    const github = createMockGithub();
    const commentsCache = createIssueCommentsCache(github, "Azure", "specs", 42);
    commentsCache.recordDeleted(1);
    github.rest.issues.listComments.mockResolvedValue({
      data: [
        { id: 1, body: "Old review" },
        { id: 2, body: "Other comment" },
      ],
    });
    const comments = await commentsCache.get();

    commentsCache.recordDeleted(1);
    commentsCache.recordDeleted(1);

    expect(await commentsCache.get()).toBe(comments);
    expect(comments).toEqual([{ id: 2, body: "Other comment" }]);
    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
  });
});
