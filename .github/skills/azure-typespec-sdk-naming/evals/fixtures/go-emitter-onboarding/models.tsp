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
