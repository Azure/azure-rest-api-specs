/** Returns true when documentation states the number, with or without thousands separators. */
export function mentionsNumber(doc: string, value: number): boolean {
  const forms = new Set([
    String(value),
    value.toLocaleString("en-US", { maximumFractionDigits: 20 }),
  ]);
  if (Number.isInteger(value)) forms.add(`${value}.0`);
  for (const form of forms) {
    const escaped = form.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    if (new RegExp(`(?<![\\d.,])${escaped}(?![\\d]|[.,]\\d)`).test(doc)) return true;
  }
  // A zero bound is commonly documented in words, such as "a positive number".
  return value === 0 && /\b(?:positive|negative|non-?negative|zero)\b/i.test(doc);
}

/** Formats a number for diagnostics, such as `2,160`. */
export function formatNumber(value: number): string {
  return value.toLocaleString("en-US", { maximumFractionDigits: 20 });
}
