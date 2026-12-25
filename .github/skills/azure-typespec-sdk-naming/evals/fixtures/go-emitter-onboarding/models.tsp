namespace Microsoft.Migrate.Waves;

@doc("Azure Resource Graph query configuration.")
model Arg {
  @doc("Azure Resource Graph query text.")
  query: string;
}

model WaveProperties {
  @doc("Azure Resource Graph configuration for the migration wave.")
  arg?: Arg;

  @doc("Display name of the migration wave.")
  displayName?: string;
}

model SecuritySummary {
  @doc("Number of findings published by CISA.")
  cisaFindingCount?: int64;
}

union ComputeType {
  @doc("GPU compute.")
  Gpu: "Gpu",

  string,
}

union RuntimeType {
  @doc("ONNX Runtime GenAI engine.")
  OnnxGenai: "OnnxGenai",

  @doc("vLLM engine. Requires GPU compute.")
  Vllm: "Vllm",

  string,
}
