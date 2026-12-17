export interface RouteSegment {
  kind: "static" | "parameter";
  /** The literal segment text, or the parameter name without braces. */
  value: string;
}

export interface ParsedRoute {
  segments: RouteSegment[];
  /** Action name after the `:` separator on the final segment, if any. */
  action?: string;
}

/** Splits an HTTP route path into static and parameter segments and its trailing `:action`. */
export function parseRoute(path: string): ParsedRoute {
  const rawSegments = path.split("/").filter((segment) => segment.length > 0);
  const segments: RouteSegment[] = [];
  let action: string | undefined;
  rawSegments.forEach((raw, index) => {
    let text = raw;
    if (index === rawSegments.length - 1) {
      const separator = findActionSeparator(text);
      if (separator >= 0) {
        action = text.slice(separator + 1);
        text = text.slice(0, separator);
      }
    }
    if (text.length === 0) return;
    const parameter = /^\{[+#./;?&]?([^}]*)\}$/.exec(text);
    segments.push(
      parameter ? { kind: "parameter", value: parameter[1] } : { kind: "static", value: text },
    );
  });
  return action === undefined ? { segments } : { segments, action };
}

function findActionSeparator(segment: string): number {
  let depth = 0;
  for (let index = 0; index < segment.length; index++) {
    const char = segment[index];
    if (char === "{") depth++;
    else if (char === "}") depth--;
    else if (char === ":" && depth === 0) return index;
  }
  return -1;
}

/** Formats route segments as a path, such as `/widgets/{widget_id}`. */
export function formatRoute(segments: readonly RouteSegment[]): string {
  return `/${segments
    .map((segment) => (segment.kind === "static" ? segment.value : `{${segment.value}}`))
    .join("/")}`;
}
