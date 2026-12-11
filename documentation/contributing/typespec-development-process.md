# Azure REST API, SDK development process with TypeSpec

## Table Of Content

1. Introduction
2. Repo setup & prerequisites
3. Creating a new TypeSpec project
4. Prepare and submit a Pull Request for reviewing
5. Generate SDK code from a TypeSpec project

### 1. Introduction

This document describes the processes of developing Azure REST APIs and SDKs with TypeSpec language. The steps below
 assumes that you are developing TypeSpec API specifications in the `azure-rest-api-specs` and `azure-rest-api-specs-pr`repos.

If you are developing within your own ADO repo first and then submitting into `azure-rest-api-specs` repos for review and
 release, you will need to copy the TypeSpec files over.

### 2. Repo setup & prerequisites

- The main repos for Azure REST APIs are [azure-rest-api-specs](https://github.com/azure/azure-rest-api-specs) and [azure-rest-api-specs-pr](https://github.com/azure/azure-rest-api-specs-pr)
 repos. The `-pr` repo contains `RPSaaSMaster` and `RPSaaSDev` branches for ProviderHub based ARM service specs.

#### 2.1 With local machine development

- [Node.js LTS](https://nodejs.org/en) satisfying the `engines.node` requirement in the root [package.json](https://github.com/Azure/azure-rest-api-specs/blob/main/package.json) (currently 24.14.1 or newer; LTS recommended).
 This repo uses [pnpm](https://pnpm.io/), pinned by the `packageManager` field in that file. From the **repository root folder**, bootstrap the pinned version and check that it is available:

  ```sh
    npm run install-pnpm
    pnpm --version
  ```

  See [Contributing](./toolchain-setup.md) for complete setup and toolchain update instructions. npm is only used to bootstrap pnpm, not to install repository dependencies.

- Run following command in the **repository root folder**. This will install required packages such as TypeSpec
 compilers and Azure Library packages.

  ```sh
     pnpm ci
  ```

- Ensure you can run the TypeSpec command within the repo folders.

  ```sh
     pnpm tsp --version
  ```

- One-time set up: Install TypeSpec VisualStudio or VS Code extensions to get syntex highlighting, tool tips in IDE:

  ```sh
    pnpm tsp code install
  ```

  OR

    ```sh
      pnpm tsp vs install
    ```

#### 2.2  VS Code with local docker .devcontainer

All prerequisites have been installed in the dev container. You should to have `Docker Desktop` and `WSL2` running if
 you are on Windows machine.

To start, you just need to install `Dev Containers` VS code extension, then open the repo path.

- VS Code will detect the .devcontainer and prompt you to reopen the workspace.

- Alternatively, you can use Command Palette -> Dev Containers: Reopen in Container.

Once VS Code reopened in Container, you can run any of the program below in the VS Code integrated terminal.

#### 2.2 VS Code in browser via GitHub codespaces

GitHub codespaces leverage the same dev container in the repo. The difference is it is hosted in cloud with VS Code in
 browser.

To start, you just need to browse to the `azure-rest-api-specs` repo, select `<> Code` drop down and follow `Codespaces`
 instructions.

### 3. Creating a new TypeSpec project

Please first review recommended folder structure detailed in the [specification folder structure guide](../specification-guidelines/specification-folder-structure-guide.md).

> [!IMPORTANT]
> Before creating a directory for a new management-plane or data-plane service, confirm the proposed organization segment and service-folder placement through the applicable review and specs-repository ownership process. For management-plane services, also confirm the resource-provider namespace through the applicable ARM review.
>
> Complete this alignment before establishing TypeSpec files, generated OpenAPI paths, publishing configuration, or SDK-generation configuration. Moving or renaming an established service directory later can affect repository automation, generated OpenAPI paths, documentation publishing, CODEOWNERS, and SDK generation.
>
> This early confirmation is intended for new services, new resource-provider namespaces, or cases where the correct repository location is unclear. Existing services should continue to use their established location unless a move has been explicitly reviewed. This guidance does not replace any other required ARM, API design, or repository review.

1. Under `[reporoot]\specification`, create service folder directly.
   - Select `(rest-api-spec repo) ARM` or `(rest-api-spec repo) Data-plane` and answer appropriate naming questions.
   - If it's ARM service, the service folder would be `specification/{organization}/resource-manager/<RPNS>/{service}`.
   - If it's Data Plane service, the service folder would be `specification/{organization}/data-plane/{service}`
2. From the new service folder, create a TypeSpec project based on the Azure template with command:

    ```sh
       pnpm tsp init https://aka.ms/typespec/azure-init
    ```
3. Compile the generated TypeSpec project with command:

    ```sh
      pnpm tsp compile .
    ```

    The generated OpenAPI files should be correctly placed in the `{service}`folders following the naming conventions.

4. Now the project has been set up. You can modify the sample and develop your own APIs with TypeSpec.

### 4. Prepare and submit a Pull Request for reviewing

1. Create a branch in your local repository for your changes.

2. Create or update the TypeSpec files for your service.

3. Add or update 'examples' files for each operation of your OpenAPI file.

   The [oav](https://github.com/Azure/oav) provides two ways to generate OpenAPI examples:

   1. Generating basic examples and then manually modify the values. It will generate two examples for each operation:
    one contains minimal properties set, the other contains the maximal properties set. Since the auto-generated
     examples consist of random values for most types, you need replace them with meaningful values.

       ```bash
       pnpm oav generate-examples openapi.json
       ```

    Note, latest OAV tool should automatically generate the following. However, if you are generating the examples manually,
     please ensure you have:
    - include `title` field and make sure it is descriptive and unique for each operation.
    - include `operationId`. This is used to match with declared operations in TypeSpec and correctly output in OpenAPI.

4. Add/update the `readme.md` file in the `{service}` folder to specify the version and location of the OpenAPI files. The `readme.md` is needed for both management-plane and data-plane services for REST API Docs generation.

   Example:[sample-readme](https://github.com/Azure/azure-rest-api-specs/blob/main/specification/widget/resource-manager/Microsoft.Widget/Widget/readme.md)

5. Generate OpenAPI files:
   - sync with the target branch in the azure-rest-api-specs repo

      ```git
       git pull upstream <target-branch>
      ```

   - in the repository root directory, run `pnpm ci`
   - in the project directory, run `pnpm tsp compile .`. This will generate OpenAPI files under `{service}` folders.

6. Ensure all generated files under `{service}` have been added to PR.

7. Send a pull request .

   - commit all your changes.
   - push your branch to the repository.
   - send a pull request from that branch.

   See the [contribution guide](../../CONTRIBUTING.md#pull-requests) for repository access and pull request requirements.

   See the ARM Wiki for information on the [supported repos and branches for management-plane services](https://armwiki.azurewebsites.net/rpaas/swaggeronboarding.html#supported-github-reposbranches).

#### 4.1 Fix the errors of PR reviewing CI checks

The CI checks result will be commented on the PR. you can refer to the [CI fix Guide](https://github.com/Azure/azure-rest-api-specs/blob/main/documentation/ci-fix.md).

Note:
Since the OpenAPI is generated from TypeSpec, to change the OpenAPI, you must update the TypeSpec file and regenerate the
 OpenAPI and avoid updating OpenAPI directly to keep the consistency between OpenAPI and TypeSpec.
For support & help, you can post a message to [TypeSpec Discussion - teams channel](https://teams.microsoft.com/l/channel/19%3A906c1efbbec54dc8949ac736633e6bdf%40thread.skype/TypeSpec%20Discussion?groupId=3e17dcb0-4257-4a30-b843-77f47f1d4121&tenantId=72f988bf-86f1-41af-91ab-2d7cd011db47).

### 5. Generate SDK code from a TypeSpec project

Refer to [Develop client libraries](https://eng.ms/docs/products/azure-developer-experience/develop/sdk-develop?tabs=management) for more details.
