import { PER_PAGE_MAX } from "../../../shared/src/github.ts";
import type { Core, GitHub } from "./github.ts";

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
 * synchronized across subsequent comment mutations in the same run.
 */
export function createIssueCommentsCache(
  github: GitHub,
  owner: string,
  repo: string,
  issue_number: number,
): IssueCommentsCache {
  let cached: IssueComment[] | undefined;
  let pending: Promise<IssueComment[]> | undefined;

  return {
    get(): Promise<IssueComment[]> {
      if (cached !== undefined) {
        return Promise.resolve(cached);
      }
      if (pending === undefined) {
        pending = (async () => {
          try {
            const fetched = (await github.paginate(github.rest.issues.listComments, {
              owner,
              repo,
              issue_number,
              per_page: PER_PAGE_MAX,
            })) as IssueComment[];
            cached = [...fetched];
            return cached;
          } finally {
            pending = undefined;
          }
        })();
      }
      return pending;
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
      if (cached === undefined) return;
      const index = cached.findIndex((comment) => comment.id === commentId);
      if (index !== -1) cached.splice(index, 1);
    },
  };
}

function normalizeCommentMarker(commentGroupName: string): string {
  return commentGroupName.startsWith("<!--") && commentGroupName.endsWith("-->")
    ? commentGroupName
    : `<!-- ${commentGroupName} -->`;
}

/**
 * Given a set of comments from an issue (or PR), finds the most recent comment containing the
 * exact HTML marker `<!-- commentGroupName -->` (or `commentGroupName` directly when already
 * wrapped in `<!-- ... -->`).
 */
export function parseExistingComments(
  comments: IssueComment[],
  commentGroupName: string,
): [number | undefined, string | undefined] {
  let commentId: number | undefined = undefined;
  let commentBody: string | undefined = undefined;
  const marker = normalizeCommentMarker(commentGroupName);

  if (comments) {
    for (const comment of comments) {
      if (comment.body?.includes(marker)) {
        commentId = comment.id;
        commentBody = comment.body;
      }
    }
  }

  return [commentId, commentBody];
}

export type CommentOrUpdateOptions = {
  commentsCache?: IssueCommentsCache;
  /** When true, only updates an existing matching comment and never creates a new one. */
  onlyIfExists?: boolean;
};

/**
 * Creates a new issue comment or updates an existing one identified by `<!-- commentIdentifier -->`.
 * @param owner - The repository owner.
 * @param repo - The repository name.
 * @param issue_number - The issue or pull request number.
 * @param body - The markdown content of the comment.
 * @param commentIdentifier - The identifier stored in the trailing HTML comment marker.
 * @param commentUser - Optional GitHub author login used to filter existing comments.
 * @param options - Optional shared comments cache and `onlyIfExists` (resolve-only) behavior.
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
  options?: CommentOrUpdateOptions,
): Promise<void> {
  const computedBody = `${body}\n${normalizeCommentMarker(commentIdentifier)}`;
  const commentsCache = options?.commentsCache;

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
      return;
    }
    await github.rest.issues.updateComment({
      owner,
      repo,
      comment_id: commentId,
      body: computedBody,
    });
    commentsCache?.recordUpdated(commentId, computedBody);
    core.info(`Updated existing comment ${commentId}.`);
    return;
  }

  if (options?.onlyIfExists) {
    return;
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
    user: newComment.user ?? (commentUser ? { login: commentUser, type: "Bot" } : null),
  });
  core.info(`Created new comment #${newComment.id}`);
}
