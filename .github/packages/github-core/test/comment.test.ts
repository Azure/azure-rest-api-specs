import { describe, expect, it } from "vitest";
import {
  createIssueCommentsCache,
  deleteStickyComment,
  findCommentByMarker,
  GITHUB_ACTIONS_BOT_LOGIN,
  resolveStickyComment,
  upsertStickyComment,
} from "../src/comment.ts";
import { createMockCore, createMockGithub } from "./mocks.ts";

describe("sticky comments and IssueCommentsCache", () => {
  it("matches only exact HTML markers authored by the specified bot user", () => {
    const comments = [
      {
        id: 1,
        body: "User spoof\n<!-- MyMarker -->",
        user: { login: "external-contributor", type: "User" },
      },
      {
        id: 2,
        body: "Substring MyMarker without HTML marker",
        user: { login: GITHUB_ACTIONS_BOT_LOGIN, type: "Bot" },
      },
      {
        id: 3,
        body: "Real bot comment\n<!-- MyMarker -->",
        user: { login: GITHUB_ACTIONS_BOT_LOGIN, type: "Bot" },
      },
    ];

    expect(findCommentByMarker(comments, "MyMarker", GITHUB_ACTIONS_BOT_LOGIN)?.id).toBe(3);
  });

  it("shares one paginated listComments fetch across upsert, no-op, resolve, and delete", async () => {
    const github = createMockGithub();
    const core = createMockCore();
    github.rest.issues.listComments.mockResolvedValue({ data: [] });
    github.rest.issues.createComment.mockResolvedValue({ data: { id: 101 } });

    const commentsCache = createIssueCommentsCache(github, "Azure", "specs", 42);

    expect(
      await upsertStickyComment({
        github,
        core,
        owner: "Azure",
        repo: "specs",
        issue_number: 42,
        body: "Hello v1",
        marker: "TestMarker",
        commentUser: GITHUB_ACTIONS_BOT_LOGIN,
        commentsCache,
      }),
    ).toBe("created");

    // Unchanged body skips updateComment and reuses the cached comment list.
    expect(
      await upsertStickyComment({
        github,
        core,
        owner: "Azure",
        repo: "specs",
        issue_number: 42,
        body: "Hello v1",
        marker: "TestMarker",
        commentUser: GITHUB_ACTIONS_BOT_LOGIN,
        commentsCache,
      }),
    ).toBe("unchanged");
    expect(github.rest.issues.updateComment).not.toHaveBeenCalled();

    // Resolve updates the existing bot-owned comment.
    expect(
      await resolveStickyComment({
        github,
        core,
        owner: "Azure",
        repo: "specs",
        issue_number: 42,
        body: "Resolved",
        marker: "TestMarker",
        commentUser: GITHUB_ACTIONS_BOT_LOGIN,
        commentsCache,
      }),
    ).toBe("updated");
    expect(github.rest.issues.updateComment).toHaveBeenCalledWith({
      owner: "Azure",
      repo: "specs",
      comment_id: 101,
      body: "Resolved\n<!-- TestMarker -->",
    });

    // Delete removes the comment and subsequent resolve sees it as absent.
    expect(
      await deleteStickyComment({
        github,
        core,
        owner: "Azure",
        repo: "specs",
        issue_number: 42,
        marker: "TestMarker",
        commentUser: GITHUB_ACTIONS_BOT_LOGIN,
        commentsCache,
      }),
    ).toBe("deleted");
    expect(
      await resolveStickyComment({
        github,
        core,
        owner: "Azure",
        repo: "specs",
        issue_number: 42,
        body: "Resolved",
        marker: "TestMarker",
        commentUser: GITHUB_ACTIONS_BOT_LOGIN,
        commentsCache,
      }),
    ).toBe("absent");

    expect(github.rest.issues.listComments).toHaveBeenCalledTimes(1);
  });
});
