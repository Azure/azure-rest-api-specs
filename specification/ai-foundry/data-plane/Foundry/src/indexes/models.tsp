import "../common/models.tsp";
import "../common/service.tsp";

namespace Azure.AI.Projects;

@doc("Index resource Definition")
@discriminator("type")
@Rest.resource("indexes")
model Index {
  @doc("Type of index")
  type: IndexType;

  ...AssetBase;
}

@doc("Azure AI Search Index Definition")
model AzureAISearchIndex extends Index {
  @doc("Type of index")
  type: IndexType.azureSearch;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Name of connection to Azure AI Search")
  @visibility(Lifecycle.Create)
  connectionName: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Name of index in Azure AI Search resource to attach")
  @visibility(Lifecycle.Create)
  indexName: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Field mapping configuration")
  @visibility(Lifecycle.Create)
  fieldMapping?: FieldMapping;
}

@doc("Managed Azure AI Search Index Definition")
model ManagedAzureAISearchIndex extends Index {
  @doc("Type of index")
  type: IndexType.managedAzureSearch;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Vector store id of managed index")
  @visibility(Lifecycle.Create)
  vectorStoreId: string;
}

@doc("CosmosDB Vector Store Index Definition")
model CosmosDBIndex extends Index {
  @doc("Type of index")
  type: IndexType.cosmosDB;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Name of connection to CosmosDB")
  @visibility(Lifecycle.Create)
  connectionName: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Name of the CosmosDB Database")
  @visibility(Lifecycle.Create)
  databaseName: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Name of CosmosDB Container")
  @visibility(Lifecycle.Create)
  containerName: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Embedding model configuration")
  @visibility(Lifecycle.Create)
  embeddingConfiguration: EmbeddingConfiguration;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Field mapping configuration")
  @visibility(Lifecycle.Create)
  fieldMapping: FieldMapping;
}

@doc("Embedding configuration class")
model EmbeddingConfiguration {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Deployment name of embedding model. It can point to a model deployment either in the parent AIServices or a connection.")
  @visibility(Lifecycle.Create)
  modelDeploymentName: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Embedding field")
  @visibility(Lifecycle.Create)
  embeddingField: string;
}

@doc("Field mapping configuration class")
model FieldMapping {
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of fields with text content")
  @visibility(Lifecycle.Create)
  contentFields: string[];

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Path of file to be used as a source of text content")
  @visibility(Lifecycle.Create)
  filepathField?: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Field containing the title of the document")
  @visibility(Lifecycle.Create)
  titleField?: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("Field containing the url of the document")
  @visibility(Lifecycle.Create)
  urlField?: string;

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of fields with vector content")
  @visibility(Lifecycle.Create)
  vectorFields?: string[];

  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  @doc("List of fields with metadata content")
  @visibility(Lifecycle.Create)
  metadataFields?: string[];
}

union IndexType {
  string,

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Azure search")
  azureSearch: "AzureSearch",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("CosmosDB")
  cosmosDB: "CosmosDBNoSqlVectorStore",

  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  @doc("Managed Azure Search")
  managedAzureSearch: "ManagedAzureSearch",
}
