type LogWarning = (message: string) => void;

export function isTypeSpecGenerated(
  content: string,
  file: string,
  logWarning: LogWarning,
): boolean {
  let json: unknown;
  try {
    json = JSON.parse(content);
  } catch (error) {
    if (!(error instanceof SyntaxError)) throw error;
    logWarning(
      `OpenAPI '${file}' cannot be parsed as JSON, so assuming not generated from TypeSpec`,
    );
    logWarning(`  ${error.message}`);
    return false;
  }
  return (
    json !== null &&
    typeof json === "object" &&
    "info" in json &&
    json.info !== null &&
    typeof json.info === "object" &&
    "x-typespec-generated" in json.info &&
    json.info["x-typespec-generated"] !== null &&
    json.info["x-typespec-generated"] !== undefined
  );
}
