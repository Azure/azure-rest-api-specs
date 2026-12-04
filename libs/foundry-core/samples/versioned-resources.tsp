import "../lib/main.tsp";

using TypeSpec.Http;
using TypeSpec.Rest;
using Microsoft.Foundry.Core;

/** A sample of versioned resources with service-selected errors and body parameters. */
@service(#{ title: "Versioned Resources Sample" })
namespace VersionedResourcesSample;

@error
model WidgetError {
  message: string;
}

@resource("widgets")
model Widget {
  @key("widgetName")
  name: string;

  value: string;
}

alias WidgetInput = InputParameters<
  Widget,
  {
    @bodyRoot widget: Widget;
  }
>;

interface Widgets
  extends StandardOperations.VersionedOperations<
      Widget,
      WidgetInput,
      {},
      {},
      WidgetError
    > {}
