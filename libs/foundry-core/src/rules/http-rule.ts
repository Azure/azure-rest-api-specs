import {
  createRule,
  type DiagnosticMessages,
  type LinterRuleContext,
  type LinterRuleDefinition,
} from "@typespec/compiler";
import { getOperationAnalysis, type FoundryOperation } from "./operation-analysis.ts";

type SyncRuleDefinition<
  Name extends string,
  Messages extends DiagnosticMessages,
  Options extends Record<string, unknown>,
> = Extract<LinterRuleDefinition<Name, Messages, Options>, { async?: false }>;

type FoundryHttpRuleDefinition<
  Name extends string,
  Messages extends DiagnosticMessages,
  Options extends Record<string, unknown>,
> = Omit<SyncRuleDefinition<Name, Messages, Options>, "create"> & {
  create(context: LinterRuleContext<Messages, Options>): {
    httpOperation(operation: FoundryOperation): void;
  };
};

/** Creates a rule that visits each cached Foundry HTTP operation once from its source operation. */
export function createFoundryHttpRule<
  const Name extends string,
  const Messages extends DiagnosticMessages,
  const Options extends Record<string, unknown> = Record<string, never>,
>(definition: FoundryHttpRuleDefinition<Name, Messages, Options>) {
  return createRule({
    ...definition,
    create(context) {
      const listener = definition.create(context);
      const { byOperation } = getOperationAnalysis(context.program);
      return {
        operation(operation) {
          for (const foundryOperation of byOperation.get(operation) ?? []) {
            listener.httpOperation(foundryOperation);
          }
        },
      };
    },
  });
}
