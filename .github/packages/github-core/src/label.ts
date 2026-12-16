import type { GitHub } from "./github.ts";

export const LabelAction = Object.freeze({
  None: "none",
  Add: "add",
  Remove: "remove",
});
export type LabelAction = (typeof LabelAction)[keyof typeof LabelAction];

/**
 * Removes a label from an issue or PR, ignoring 404 when the label is already absent.
 */
export async function removeLabelIfPresent(
  github: GitHub,
  owner: string,
  repo: string,
  issueNumber: number,
  label: string,
): Promise<void> {
  try {
    await github.rest.issues.removeLabel({
      owner,
      repo,
      issue_number: issueNumber,
      name: label,
    });
  } catch (error) {
    if (error instanceof Error && "status" in error && error.status === 404) {
      return;
    }
    throw error;
  }
}
