/**
 * ARM auto-signoff label names.
 */
export const ArmAutoSignoffLabel = Object.freeze({
  ArmSignedOff: "ARMSignedOff",
  ArmManualSignoffRequired: "ARMManualSignoffRequired",
  ArmAutoSignedOff: "ARMAutoSignedOff",
  ArmAutoSignedOffIncrementalTSP: "ARMAutoSignedOff-IncrementalTSP",
  ArmAutoSignedOffTrivial: "ARMAutoSignedOff-Trivial",
});
export type ArmAutoSignoffLabel = (typeof ArmAutoSignoffLabel)[keyof typeof ArmAutoSignoffLabel];

/** Legacy markers from the retired auto-signoff workflow; replaced by `ARMAutoSignedOff`. */
export const legacyAutoSignoffMarkers: readonly ArmAutoSignoffLabel[] = Object.freeze([
  ArmAutoSignoffLabel.ArmAutoSignedOffIncrementalTSP,
  ArmAutoSignoffLabel.ArmAutoSignedOffTrivial,
]);

/**
 * Markers that make `ARMSignedOff` automation-owned. `ARMSignedOff` without any marker is a human
 * approval.
 */
export const autoSignoffMarkers: readonly ArmAutoSignoffLabel[] = Object.freeze([
  ArmAutoSignoffLabel.ArmAutoSignedOff,
  ...legacyAutoSignoffMarkers,
]);

/** A reviewer hold, never an approval or a request for another automated review. */
export const ARM_HUMAN_REVIEW_REQUIRED = "ARMHumanReviewRequired";

/** Checked both when deciding a grant and when applying its delayed artifacts. */
export function labelsAllowAutoSignoff(labels: string[]): boolean {
  return (
    labels.includes("ARMReview") &&
    !labels.includes("NotReadyForARMReview") &&
    !labels.includes("ARMChangesRequested") &&
    !labels.includes(ARM_HUMAN_REVIEW_REQUIRED) &&
    !labels.includes(ArmAutoSignoffLabel.ArmManualSignoffRequired) &&
    (!labels.includes("SuppressionReviewRequired") || labels.includes("Approved-Suppression"))
  );
}
