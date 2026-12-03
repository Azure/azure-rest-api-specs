import { describe, expect, it, vi } from "vitest";
import { enforceForkPrPolicy, ACCESS_URL } from "../src/fork-pr-policy.ts";
import {
  createMockContext,
  createMockCore,
  createMockGithub,
} from "@azure-tools/github-core/test/mocks";

describe("enforceForkPrPolicy", () => {
  function setup(headRepo: string | null, userType = "User") {
    const update = vi.fn();
    const github = createMockGithub();
    Object.assign(github.rest.pulls, { update });
    const context = Object.assign(createMockContext(), {
      eventName: "pull_request_target",
      payload: {
        repository: { full_name: "owner/repo" },
        pull_request: {
          number: 7,
          user: { login: "alice", type: userType },
          head: { repo: headRepo ? { full_name: headRepo } : null },
        },
      },
    });
    return { github, context, core: createMockCore(), update };
  }

  it.each([
    ["fork", "alice/repo", "User"],
    ["deleted fork", null, "User"],
    ["bot's fork", "bot/repo", "Bot"],
  ])("comments and closes PRs from a %s", async (_, headRepo, userType) => {
    const args = setup(headRepo, userType);
    await enforceForkPrPolicy(args);

    const [{ body }] = args.github.rest.issues.createComment.mock.calls[0] as [{ body: string }];
    expect(body).toContain(ACCESS_URL);
    expect(body).toContain("https://github.com/owner/repo/issues/new/choose");
    expect(args.update).toHaveBeenCalledWith({
      owner: "owner",
      repo: "repo",
      pull_number: 7,
      state: "closed",
    });
  });

  it("leaves same-repository PRs open", async () => {
    const args = setup("owner/repo");
    await enforceForkPrPolicy(args);
    expect(args.github.rest.issues.createComment).not.toHaveBeenCalled();
    expect(args.update).not.toHaveBeenCalled();
  });
});
