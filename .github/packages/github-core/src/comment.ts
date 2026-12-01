import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import type { Core, GitHub } from "./github.ts";

export const GITHUB_ACTIONS_BOT_LOGIN = "github-actions[bot]";

export type IssueComment = {
  id: number;
  body?: string;
  user?: {
    login: string;
    type?: string;
  } | null;
};

export type IssueCommentsCache = {
  get: () => Promise<IssueComment[]>;
  recordCreated: (comment: IssueComment) => void;
  recordUpdated: (commentId: number, body: string) => void;
  recordDeleted: (commentId: number) => void;
};

/**
 * Lazily fetches all comments on an issue/PR once via pagination and keeps the in-memory list
 * synchronized across subsequent comment creations, updates, and deletions in the same run.
 */
export function createIssueCommentsCache(
  github: GitHub,
  owner: string,
  repo: string,
  issue_number: number,
): IssueCommentsCache {
  let cached: IssueComment[] | undefined;

  return {
    async get(): Promise<IssueComment[]> {
      if (cached === undefined) {
        const fetched = (await github.paginate(github.rest.issues.listComments, {
          owner,
          repo,
          issue_number,
          per_page: PER_PAGE_MAX,
        })) as IssueComment[];
        cached = [...fetched];
      }
      return cached;
    },
    recordCreated(comment: IssueComment): void {
      if (cached !== undefined) {
        cached.push(comment);
      }
    },
    recordUpdated(commentId: number, body: string): void {
      if (cached === undefined) {
        return;
      }
      const existing = cached.find((comment) => comment.id === commentId);
      if (existing) {
        existing.body = body;
      }
    },
    recordDeleted(commentId: number): void {
      if (cached === undefined) {
        return;
      }
      cached = cached.filter((comment) => comment.id !== commentId);
    },
  };
}

export function formatCommentMarker(marker: string): string {
  return `<!-- ${marker} -->`;
}

/**
 * Finds the most recent comment carrying the exact HTML marker `<!-- ${marker} -->`,
 * optionally restricted to comments authored by `commentUser`.
 */
export function findCommentByMarker(
  comments: readonly IssueComment[],
  marker: string,
  commentUser?: string,
): IssueComment | undefined {
  const htmlMarker = formatCommentMarker(marker);
  let matched: IssueComment | undefined;
  for (const comment of comments) {
    if (commentUser && comment.user?.login !== commentUser) {
      continue;
    }
    if (comment.body?.includes(htmlMarker)) {
      matched = comment;
    }
  }
  return matched;
}

/**
 * Given a set of comments from an issue (or PR) for a specific user, grab the one that contains the specified comment group name.
 *
 * If the comment group name is not found, this function should return undefined.
 * @param comments - The list of comments to search through.
 * @param commentGroupName - The name of the comment group to search for in the comments. This is merely a "category" that
 * will allow the comment to be identified and updated later in a context where there are MULTIPLE github comments being left by token.
 * This is a bit more future proofed than merely assuming the first comment by the GITHUB_TOKEN user is the one we want to update.
 * @returns Resolves when the comment is created or updated.
 */
export function parseExistingComments(
  comments: IssueComment[],
  commentGroupName: string,
): [number | undefined, string | undefined] {
  let commentId: number | undefined = undefined;

  let commentBody: string | undefined = undefined;

  if (comments) {
    comments.map((comment) => {
      // When we create or update this comment, we will always leave behind
      // <!-- commentGroupName --> in the body of the comment.
      // This allows us to identify the comment later on. We need to return the body
      // so we can know if we need to update it or not. If it's the same body content
      // we will no-op on the update.
      if (comment.body?.includes(commentGroupName)) {
        commentId = comment.id;
        commentBody = comment.body;
      }
    });
  }

  return [commentId, commentBody];
}

export type StickyCommentOptions = {
  github: GitHub;
  core: Core;
  owner: string;
  repo: string;
  issue_number: number;
  marker: string;
  commentUser?: string;
  commentsCache?: IssueCommentsCache;
};

/**
 * Creates or updates a sticky comment identified by `<!-- ${marker} -->`, skipping writes when
 * the rendered body is unchanged and reusing `commentsCache` when provided.
 */
export async function upsertStickyComment({
  github,
  core,
  owner,
  repo,
  issue_number,
  body,
  marker,
  commentUser,
  commentsCache,
}: StickyCommentOptions & { body: string }): Promise<"created" | "updated" | "unchanged"> {
  const computedBody = `${body}\n${formatCommentMarker(marker)}`;
  const comments = commentsCache
    ? await commentsCache.get()
    : ((await github.paginate(github.rest.issues.listComments, {
        owner,
        repo,
        issue_number,
        per_page: PER_PAGE_MAX,
      })) as IssueComment[]);

  const existing = findCommentByMarker(comments, marker, commentUser);

  if (existing) {
    if (existing.body === computedBody) {
      core.info(`No update needed for comment ${existing.id}.`);
      return "unchanged";
    }
    await github.rest.issues.updateComment({
      owner,
      repo,
      comment_id: existing.id,
      body: computedBody,
    });
    commentsCache?.recordUpdated(existing.id, computedBody);
    core.info(`Updated existing comment ${existing.id}.`);
    return "updated";
  }

  const { data: newComment } = await github.rest.issues.createComment({
    owner,
    repo,
    issue_number,
    body: computedBody,
  });
  commentsCache?.recordCreated({
    id: newComment.id,
    body: computedBody,
    user: commentUser ? { login: commentUser, type: "Bot" } : newComment.user,
  });
  core.info(`Created new comment #${newComment.id}`);
  return "created";
}

/**
 * Updates an existing sticky comment to a resolved body if one exists, skipping when unchanged
 * and no-oping when no prior matching comment exists.
 */
export async function resolveStickyComment({
  github,
  core,
  owner,
  repo,
  issue_number,
  body,
  marker,
  commentUser,
  commentsCache,
}: StickyCommentOptions & { body: string }): Promise<"updated" | "unchanged" | "absent"> {
  const computedBody = `${body}\n${formatCommentMarker(marker)}`;
  const comments = commentsCache
    ? await commentsCache.get()
    : ((await github.paginate(github.rest.issues.listComments, {
        owner,
        repo,
        issue_number,
        per_page: PER_PAGE_MAX,
      })) as IssueComment[]);

  const existing = findCommentByMarker(comments, marker, commentUser);
  if (!existing) {
    return "absent";
  }
  if (existing.body === computedBody) {
    core.info(`No update needed for comment ${existing.id}.`);
    return "unchanged";
  }

  await github.rest.issues.updateComment({
    owner,
    repo,
    comment_id: existing.id,
    body: computedBody,
  });
  commentsCache?.recordUpdated(existing.id, computedBody);
  core.info(`Updated existing comment ${existing.id}.`);
  return "updated";
}

/**
 * Deletes an existing sticky comment if one exists; no-ops otherwise.
 */
export async function deleteStickyComment({
  github,
  core,
  owner,
  repo,
  issue_number,
  marker,
  commentUser,
  commentsCache,
}: StickyCommentOptions): Promise<"deleted" | "absent"> {
  const comments = commentsCache
    ? await commentsCache.get()
    : ((await github.paginate(github.rest.issues.listComments, {
        owner,
        repo,
        issue_number,
        per_page: PER_PAGE_MAX,
      })) as IssueComment[]);

  const existing = findCommentByMarker(comments, marker, commentUser);
  if (!existing) {
    return "absent";
  }

  await github.rest.issues.deleteComment({
    owner,
    repo,
    comment_id: existing.id,
  });
  commentsCache?.recordDeleted(existing.id);
  core.info(`Deleted existing comment ${existing.id}.`);
  return "deleted";
}

/**
 * Creates a new issue comment or updates an existing one.
 * @param owner - The repository owner.
 * @param repo - The repository name.
 * @param issue_number - The issue or pull request number.
 * @param body - The markdown content of the comment.
 * @param commentIdentifier - The value that will be stored in an html comment so we can retrieve this comment later
 * @param commentUser - Optional GitHub author login used to filter existing
 * comments. When omitted, comments from all authors are considered.
 * @param commentsCache - Optional shared comments cache to avoid redundant listComments pagination.
 * @returns Resolves when the comment is created or updated.
 */
export async function commentOrUpdate(
  github: GitHub,
  core: Core,
  owner: string,
  repo: string,
  issue_number: number,
  body: string,
  commentIdentifier: string,
  commentUser?: string,
  commentsCache?: IssueCommentsCache,
): Promise<void> {
  const computedBody = body + `\n<!-- ${commentIdentifier} -->`;

  let comments: IssueComment[] = commentsCache
    ? await commentsCache.get()
    : ((await github.paginate(github.rest.issues.listComments, {
        owner,
        repo,
        issue_number,
        per_page: PER_PAGE_MAX,
      })) as IssueComment[]);

  if (commentUser) {
    comments = comments.filter((comment) => comment.user?.login === commentUser);
  }
  const [commentId, commentBody] = parseExistingComments(comments, commentIdentifier);

  if (commentId) {
    if (commentBody === computedBody) {
      core.info(`No update needed for comment ${commentId}.`);
      return; // No-op if the body is the same
    }
    await github.rest.issues.updateComment({
      owner,
      repo,
      comment_id: commentId,
      body: computedBody,
    });
    commentsCache?.recordUpdated(commentId, computedBody);
    core.info(`Updated existing comment ${commentId}.`);
  } else {
    // Create a new comment
    const { data: newComment } = await github.rest.issues.createComment({
      owner,
      repo,
      issue_number,
      body: computedBody,
    });
    commentsCache?.recordCreated({
      id: newComment.id,
      body: computedBody,
      user: commentUser ? { login: commentUser, type: "Bot" } : newComment.user,
    });
    core.info(`Created new comment #${newComment.id}`);
  }
}
