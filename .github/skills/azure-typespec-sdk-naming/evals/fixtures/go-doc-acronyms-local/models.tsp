namespace Microsoft.FoundryLocal;

@doc("Supported compute types for a model deployment.")
union ComputeType {
  @doc("CPU compute.")
  Cpu: "Cpu",

  @doc("GPU compute.")
  Gpu: "Gpu",

  string,
}

@doc("Inference runtime engine that serves the model.")
union RuntimeType {
  @doc("ONNX Runtime GenAI engine.")
  OnnxGenai: "OnnxGenai",

  @doc("vLLM engine. Requires GPU compute.")
  Vllm: "Vllm",

  string,
}
