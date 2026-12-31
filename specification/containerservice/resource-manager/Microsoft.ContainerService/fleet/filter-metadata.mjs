import { setExtension } from "@typespec/openapi";

// Mark the parameter for the local emitter. It uses the projected enums and
// model to emit named keys, operators, and value types without changing the
// free-form string accepted by the wire parameter.
function fleetFilter(context, target, keys, fields, operator) {
  setExtension(context.program, target, "x-fleet-filter", {
    keyEnum: keys.name,
    fieldModel: fields.name,
    operatorEnum: operator.enum.name,
  });
}

export const $decorators = {
  "Microsoft.ContainerService": { fleetFilter },
};
