import "./models.tsp";
import "../common/servicepatterns.tsp";
import "../common/models.tsp";

using TypeSpec.Versioning;

namespace Azure.AI.Projects;

alias ListIndexVersionParameters = {};

@tag("Indexes")
interface Indexes
  extends VersionedOperations<
      Index,
      InputParameters<Index, "index">,
      ListIndexVersionParameters,
      ListIndexVersionParameters
    > {}
