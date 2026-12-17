import type { ModelProperty, Program } from "@typespec/compiler";
import { isBody, isBodyRoot, isMetadata } from "@typespec/http";

/** Returns true when the property carries HTTP metadata or is the HTTP body itself. */
export function isHttpMetadataOrBody(program: Program, property: ModelProperty): boolean {
  return (
    isMetadata(program, property) || isBody(program, property) || isBodyRoot(program, property)
  );
}
