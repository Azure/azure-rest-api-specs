import { beforeEach, describe, expect, it, vi } from "vitest";
import {
  downloadAzurePipelineArtifactArchive,
  downloadAzurePipelineArtifactFile,
  downloadLatestRunArtifactText,
  fetchFailedArtifact,
  getAdoBuildInfoFromUrl,
  getAzurePipelineArtifact,
  resolveAzurePipelineArtifact,
  resolveAzurePipelineArtifactPair,
} from "../src/artifacts.ts";
import { createMockCore, createMockGithub } from "./mocks.ts";

// Mock dependencies
vi.mock("../src/context.ts", () => ({
  extractInputs: vi.fn(),
}));

const mockFetch: import("vitest").Mock<
  (input: string, init?: RequestInit) => Promise<Partial<Response>>
> = vi.fn();

// Mock global fetch
global.fetch = mockFetch as import("vitest").MockedFunction<typeof fetch>;

const mockCore = createMockCore();

describe("getAzurePipelineArtifact function", () => {
  const inputs = {
    ado_build_id: "12345",
    ado_project_url: "https://dev.azure.com/project",
    artifactName: "spec-gen-sdk-artifact",
    artifactFileName: "spec-gen-sdk-artifact.json",
    core: mockCore,
  };

  // Reset mocks before each test
  beforeEach(() => {
    vi.resetAllMocks();
  });

  it("should pass headers to fetchFailedArtifact when using fallback mechanism", async () => {
    const testToken = "test-auth-token";
    const expectedHeaders = {
      "Content-Type": "application/json",
      Authorization: `Bearer ${testToken}`,
    };

    // Mock initial fetch failure with 404
    const mockInitialResponse = {
      ok: false,
      status: 404,
      statusText: "Not Found",
      text: vi.fn().mockResolvedValue("Artifact not found"),
    };

    // Mock list artifacts response
    const mockListResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        value: [
          {
            name: "spec-gen-sdk-artifact-FailedAttempt1",
            resource: { downloadUrl: "https://example.com/download2" },
          },
        ],
      }),
      status: 200,
      statusText: "OK",
    };

    // Mock response for fetching specific failed artifact
    const mockFailedArtifactResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        resource: {
          downloadUrl: "https://example.com/failed-artifact-download?format=zip",
        },
      }),
      status: 200,
      statusText: "OK",
    };

    // Mock successful download of artifact content
    const mockContentResponse = {
      ok: true,
      text: vi.fn().mockResolvedValue(JSON.stringify({ failedData: true })),
    };

    // Setup fetch to capture headers and return appropriate responses
    mockFetch.mockImplementation((url, options) => {
      // For all calls, verify the headers include the authorization token
      if (options && options.headers) {
        expect(options.headers).toEqual(expectedHeaders);
      }

      // First attempted artifact request with 404
      if (url.includes(`artifacts?artifactName=${inputs.artifactName}&api-version=7.0`)) {
        return Promise.resolve(mockInitialResponse);
      }
      // List all artifacts request
      else if (url.includes("artifacts?api-version=7.0") && !url.includes("artifactName=")) {
        return Promise.resolve(mockListResponse);
      }
      // Request for failed artifact
      else if (url.includes("artifactName=spec-gen-sdk-artifact-FailedAttempt1")) {
        return Promise.resolve(mockFailedArtifactResponse);
      }
      // Content download request
      else if (url.includes("format=file&subPath=")) {
        return Promise.resolve(mockContentResponse);
      }

      return Promise.resolve({
        ok: false,
        status: 404,
        statusText: "URL not matched in test mock",
        text: vi.fn().mockResolvedValue("URL not matched in test mock"),
      });
    });

    // Call function with fallbackToFailedArtifact set to true
    const result = await getAzurePipelineArtifact({
      ...inputs,
      token: testToken,
      fallbackToFailedArtifact: true,
    });

    // Verify result contains the data from the failed artifact
    expect(result).toEqual({
      artifactData: JSON.stringify({
        failedData: true,
      }),
    });

    // Verify fetch was called multiple times with the auth headers
    expect(global.fetch).toHaveBeenCalledWith(
      expect.any(String),
      expect.objectContaining({
        headers: expectedHeaders,
      }),
    );
    expect(mockFetch).toHaveBeenCalledTimes(4);
    expect(String(mockFetch.mock.calls[0][0])).toContain(`artifactName=${inputs.artifactName}`);
    expect(String(mockFetch.mock.calls[1][0])).toContain("artifacts?api-version=7.0");
    expect(String(mockFetch.mock.calls[1][0])).not.toContain("artifactName=");
    expect(String(mockFetch.mock.calls[2][0])).toContain(
      "artifactName=spec-gen-sdk-artifact-FailedAttempt1",
    );
    expect(String(mockFetch.mock.calls[3][0])).toContain("format=file&subPath=");
  });

  it("should include authorization header when token is provided", async () => {
    const testToken = "test-auth-token";

    // Mock fetch responses
    const mockArtifactResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        resource: {
          downloadUrl: "https://dev.azure.com/download?format=zip",
        },
      }),
      text: vi.fn(),
    };

    const mockContentResponse = {
      ok: true,
      text: vi.fn().mockResolvedValue(JSON.stringify({ labelAction: true })),
    };

    // Setup fetch with a spy to capture the headers
    mockFetch.mockImplementation((url, options) => {
      if (url.includes("artifacts?artifactName=")) {
        // Verify headers contain Authorization
        expect(options?.headers).toHaveProperty("Authorization", `Bearer ${testToken}`);
        return Promise.resolve(mockArtifactResponse);
      } else {
        // Verify headers contain Authorization for the content download as well
        expect(options?.headers).toHaveProperty("Authorization", `Bearer ${testToken}`);
        return Promise.resolve(mockContentResponse);
      }
    });

    // Call function with token
    const result = await getAzurePipelineArtifact({
      ...inputs,
      token: testToken,
    });

    // Verify result
    expect(result).toEqual({
      artifactData: JSON.stringify({ labelAction: true }),
    });

    // Verify fetch was called with the right headers
    expect(global.fetch).toHaveBeenCalledWith(
      expect.any(String),
      expect.objectContaining({
        headers: expect.objectContaining({
          "Content-Type": "application/json",
          Authorization: `Bearer ${testToken}`,
        }) as unknown,
      }),
    );
  });

  it("should handle API failure", async () => {
    // Mock fetch failure
    mockFetch.mockResolvedValue({
      ok: false,
      status: 500,
      statusText: "Server Error",
      text: vi.fn().mockResolvedValue("Artifact not found"),
    });

    // Call function
    const result = await getAzurePipelineArtifact({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactName: inputs.artifactName,
      artifactFileName: inputs.artifactFileName,
      core: inputs.core,
    });

    // Verify result uses default values when artifact fetch fails
    expect(result).toEqual({
      artifactData: "",
    });

    // Verify error was logged
    expect(mockCore.error).toHaveBeenCalled();
  });

  it("should complete without op when artifact does not exist", async () => {
    // Mock fetch failure
    mockFetch.mockResolvedValue({
      ok: false,
      status: 404,
      statusText: "Not Found",
      text: vi.fn().mockResolvedValue("Artifact not found"),
    });

    // Call function
    const result = await getAzurePipelineArtifact({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactName: inputs.artifactName,
      artifactFileName: inputs.artifactFileName,
      core: inputs.core,
    });

    // Verify result uses default values when artifact fetch fails
    expect(result).toEqual({
      artifactData: "",
    });
  });

  it("should fallback to failed artifacts when specified and primary artifact not found", async () => {
    // Mock initial fetch failure with 404
    const mockInitialResponse = {
      ok: false,
      status: 404,
      statusText: "Not Found",
      text: vi.fn().mockResolvedValue("Artifact not found"),
    };

    // Mock list artifacts response
    const mockListResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        value: [
          {
            name: "spec-gen-sdk-artifact-FailedAttempt2",
            resource: { downloadUrl: "https://example.com/download1" },
          },
          {
            name: "spec-gen-sdk-artifact-FailedAttempt1",
            resource: { downloadUrl: "https://example.com/download2" },
          },
        ],
      }),
      status: 200,
      statusText: "OK",
    };

    // Mock response for fetching specific failed artifact
    const mockFailedArtifactResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        resource: {
          downloadUrl: "https://example.com/failed-artifact-download?format=zip",
        },
      }),
      status: 200,
      statusText: "OK",
    };

    // Mock successful download of artifact content
    const mockContentResponse = {
      ok: true,
      text: vi.fn().mockResolvedValue(
        JSON.stringify({
          failedData: true,
        }),
      ),
    };

    // Setup fetch to return different responses based on the URL
    mockFetch.mockImplementation((url) => {
      // First attempted artifact request with 404
      if (url.includes(`artifacts?artifactName=${inputs.artifactName}&api-version=7.0`)) {
        return Promise.resolve(mockInitialResponse);
      }
      // List all artifacts request
      else if (url.includes("artifacts?api-version=7.0") && !url.includes("artifactName=")) {
        return Promise.resolve(mockListResponse);
      }
      // Request for failed artifact - notice we use the first item from mockListResponse
      else if (url.includes("artifactName=spec-gen-sdk-artifact-FailedAttempt2")) {
        return Promise.resolve(mockFailedArtifactResponse);
      }
      // Content download request
      else if (url.includes("format=file&subPath=")) {
        return Promise.resolve(mockContentResponse);
      }
      return Promise.resolve({
        ok: false,
        status: 404,
        statusText: "URL not matched in test mock",
        text: vi.fn().mockResolvedValue("URL not matched in test mock"),
      });
    });

    // Call function with fallbackToFailedArtifact set to true
    const result = await getAzurePipelineArtifact({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactName: inputs.artifactName,
      artifactFileName: inputs.artifactFileName,
      core: inputs.core,
      fallbackToFailedArtifact: true,
    });

    // Verify result contains the data from the failed artifact
    expect(result).toEqual({
      artifactData: JSON.stringify({
        failedData: true,
      }),
    });
  });

  it("should throw error if resource is empty from the artifact api response", async () => {
    // Mock artifact responses with 'remove' action
    const mockArtifactResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({}),
    };

    // Setup fetch to return different responses for each call
    mockFetch.mockResolvedValue(mockArtifactResponse);

    // Call function and expect it to throw
    await expect(
      getAzurePipelineArtifact({
        ado_build_id: inputs.ado_build_id,
        ado_project_url: inputs.ado_project_url,
        artifactName: inputs.artifactName,
        artifactFileName: inputs.artifactFileName,
        core: inputs.core,
      }),
    ).rejects.toThrow();
  });

  it("should throw error if missing download url from the artifact api response", async () => {
    // Mock artifact responses with 'remove' action
    const mockArtifactResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        resource: {},
      }),
    };

    // Setup fetch to return different responses for each call
    mockFetch.mockResolvedValue(mockArtifactResponse);

    // Call function and expect it to throw
    await expect(
      getAzurePipelineArtifact({
        ado_build_id: inputs.ado_build_id,
        ado_project_url: inputs.ado_project_url,
        artifactName: inputs.artifactName,
        artifactFileName: inputs.artifactFileName,
        core: inputs.core,
      }),
    ).rejects.toThrow();
  });

  it("should throw error when fail to fetch artifact content", async () => {
    // Mock fetch responses
    // First fetch - artifact metadata
    const mockArtifactResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        resource: {
          downloadUrl: "https://dev.azure.com/download?format=zip",
        },
      }),
      text: vi.fn(),
    };

    // Second fetch - artifact content
    const mockContentResponse = {
      ok: false,
      status: 404,
      statusText: "Not Found",
      text: vi.fn().mockResolvedValue("Artifact not found"),
    };

    // Setup fetch to return different responses for each call
    mockFetch.mockImplementation((url) => {
      if (url.includes("artifacts?artifactName=")) {
        return Promise.resolve(mockArtifactResponse);
      } else {
        return Promise.resolve(mockContentResponse);
      }
    });

    // Call function and expect it to throw
    await expect(
      getAzurePipelineArtifact({
        ado_build_id: inputs.ado_build_id,
        ado_project_url: inputs.ado_project_url,
        artifactName: inputs.artifactName,
        artifactFileName: inputs.artifactFileName,
        core: inputs.core,
      }),
    ).rejects.toThrow();
  });

  it("should handle exception during processing", async () => {
    // Mock fetch to throw an error
    mockFetch.mockImplementation(() => {
      throw new Error("Network error");
    });

    // Start the async operation that will retry
    const promise = getAzurePipelineArtifact({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactName: inputs.artifactName,
      artifactFileName: inputs.artifactFileName,
      core: inputs.core,
      // Change default retry delay from 1000ms to 1ms to reduce test time
      retryOptions: { initialDelayMs: 1 },
    });

    // Now expect the promise to reject
    await expect(promise).rejects.toThrow("Network error");
  }, 10000);

  it("should return artifact content", async () => {
    // Mock fetch responses
    // First fetch - artifact metadata
    const mockArtifactResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        resource: {
          downloadUrl: "https://dev.azure.com/download?format=zip",
        },
      }),
      text: vi.fn(),
    };

    // Second fetch - artifact content
    const mockContentResponse = {
      ok: true,
      text: vi.fn().mockResolvedValue(
        JSON.stringify({
          labelAction: true,
        }),
      ),
    };

    // Setup fetch to return different responses for each call
    mockFetch.mockImplementation((url) => {
      if (url.includes("artifacts?artifactName=")) {
        return Promise.resolve(mockArtifactResponse);
      } else {
        return Promise.resolve(mockContentResponse);
      }
    });

    // Call function
    const result = await getAzurePipelineArtifact({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactName: inputs.artifactName,
      artifactFileName: inputs.artifactFileName,
      core: inputs.core,
    });
    // Verify result
    expect(result).toEqual({
      artifactData: JSON.stringify({
        labelAction: true,
      }),
    });
  });

  it("resolves metadata once and reuses the target for multiple file downloads", async () => {
    mockFetch.mockImplementation((url) => {
      if (url.includes("artifacts?artifactName=")) {
        return Promise.resolve({
          ok: true,
          json: vi.fn().mockResolvedValue({
            resource: {
              downloadUrl: "https://dev.azure.com/download?format=zip",
            },
          }),
        });
      }
      return Promise.resolve({
        ok: true,
        text: vi.fn().mockResolvedValue(String(url).includes("one.patch") ? "one" : "two"),
      });
    });

    const resolution = await resolveAzurePipelineArtifact(inputs);
    expect(resolution.status).toBe("found");
    if (resolution.status !== "found") {
      throw new Error("Expected resolved artifact");
    }
    const first = await downloadAzurePipelineArtifactFile({
      artifact: resolution.artifact,
      artifactFileName: "one.patch",
    });
    const second = await downloadAzurePipelineArtifactFile({
      artifact: resolution.artifact,
      artifactFileName: "two.patch",
    });

    expect(first).toBe("one");
    expect(second).toBe("two");
    expect(
      mockFetch.mock.calls.filter(([url]) => String(url).includes("artifacts?artifactName=")),
    ).toHaveLength(1);
  });

  it("preserves the selected failed-attempt artifact name", async () => {
    const failedArtifactName = "spec-gen-sdk-artifact-FailedAttempt2";
    mockFetch.mockImplementation((url) => {
      if (url.includes(`artifactName=${inputs.artifactName}&`)) {
        return Promise.resolve({
          ok: false,
          status: 404,
          statusText: "Not Found",
        });
      }
      if (url.includes("artifacts?api-version=7.0")) {
        return Promise.resolve({
          ok: true,
          json: vi.fn().mockResolvedValue({
            value: [{ name: failedArtifactName }],
          }),
        });
      }
      return Promise.resolve({
        ok: true,
        json: vi.fn().mockResolvedValue({
          name: failedArtifactName,
          resource: {
            downloadUrl: "https://dev.azure.com/failed-download?format=zip",
          },
        }),
      });
    });

    const resolution = await resolveAzurePipelineArtifact({
      ...inputs,
      fallbackToFailedArtifact: true,
    });

    expect(resolution).toMatchObject({
      status: "found",
      artifact: { artifactName: failedArtifactName },
    });
  });

  it("resolves both artifacts from the newest common attempt", async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: vi.fn().mockResolvedValue({
        value: [
          {
            name: "packages-FailedAttempt2",
            resource: { downloadUrl: "https://dev.azure.com/packages-2" },
          },
          {
            name: "spec-gen-sdk-artifact-FailedAttempt2",
            resource: { downloadUrl: "https://dev.azure.com/spec-gen-2" },
          },
          {
            name: "spec-gen-sdk-artifact-FailedAttempt10",
            resource: { downloadUrl: "https://dev.azure.com/spec-gen-10" },
          },
          {
            name: "packages-FailedAttempt10",
            resource: { downloadUrl: "https://dev.azure.com/packages-10" },
          },
        ],
      }),
    });

    const resolution = await resolveAzurePipelineArtifactPair({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactNames: ["spec-gen-sdk-artifact", "packages"],
      core: mockCore,
    });

    expect(resolution).toMatchObject({
      status: "found",
      artifacts: [
        { artifactName: "spec-gen-sdk-artifact-FailedAttempt10" },
        { artifactName: "packages-FailedAttempt10" },
      ],
    });
    expect(mockFetch).toHaveBeenCalledTimes(1);
  });

  it("does not fetch the timeline when only successful artifacts exist", async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: vi.fn().mockResolvedValue({
        value: [
          {
            name: "spec-gen-sdk-artifact",
            source: "successful-job",
            resource: { downloadUrl: "https://dev.azure.com/spec-gen" },
          },
          {
            name: "packages",
            source: "successful-job",
            resource: { downloadUrl: "https://dev.azure.com/packages" },
          },
        ],
      }),
    });

    const resolution = await resolveAzurePipelineArtifactPair({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactNames: ["spec-gen-sdk-artifact", "packages"],
      core: mockCore,
    });

    expect(resolution).toMatchObject({
      status: "found",
      artifacts: [{ artifactName: "spec-gen-sdk-artifact" }, { artifactName: "packages" }],
    });
    expect(mockFetch).toHaveBeenCalledTimes(1);
  });

  it("prefers the newest complete retry pair over initial-attempt artifacts", async () => {
    mockFetch.mockImplementation((url) =>
      Promise.resolve({
        ok: true,
        json: vi.fn().mockResolvedValue(
          url.includes("/timeline?")
            ? {
                records: [
                  {
                    id: "initial-job",
                    type: "Job",
                    attempt: 1,
                    previousAttempts: [],
                  },
                ],
              }
            : {
                value: [
                  {
                    name: "spec-gen-sdk-artifact",
                    source: "initial-job",
                    resource: { downloadUrl: "https://dev.azure.com/spec-gen" },
                  },
                  {
                    name: "spec-gen-sdk-artifact-FailedAttempt2",
                    resource: { downloadUrl: "https://dev.azure.com/spec-gen-2" },
                  },
                  {
                    name: "packages-FailedAttempt2",
                    resource: { downloadUrl: "https://dev.azure.com/packages-2" },
                  },
                ],
              },
        ),
      }),
    );

    const resolution = await resolveAzurePipelineArtifactPair({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactNames: ["spec-gen-sdk-artifact", "packages"],
      core: mockCore,
    });

    expect(resolution).toMatchObject({
      status: "found",
      artifacts: [
        { artifactName: "spec-gen-sdk-artifact-FailedAttempt2" },
        { artifactName: "packages-FailedAttempt2" },
      ],
    });
  });

  it("pairs differently named artifacts from the initial job attempt", async () => {
    mockFetch.mockImplementation((url) =>
      Promise.resolve({
        ok: true,
        json: vi.fn().mockResolvedValue(
          url.includes("/timeline?")
            ? {
                records: [
                  {
                    id: "initial-job",
                    type: "Job",
                    attempt: 1,
                    previousAttempts: [],
                  },
                ],
              }
            : {
                value: [
                  {
                    name: "spec-gen-sdk-artifact",
                    source: "initial-job",
                    resource: { downloadUrl: "https://dev.azure.com/spec-gen" },
                  },
                  {
                    name: "packages-FailedAttempt1",
                    resource: { downloadUrl: "https://dev.azure.com/packages-1" },
                  },
                ],
              },
        ),
      }),
    );

    const resolution = await resolveAzurePipelineArtifactPair({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactNames: ["spec-gen-sdk-artifact", "packages"],
      core: mockCore,
    });

    expect(resolution).toMatchObject({
      status: "found",
      artifacts: [
        { artifactName: "spec-gen-sdk-artifact" },
        { artifactName: "packages-FailedAttempt1" },
      ],
    });
  });

  it("prefers the newest retry pair over the initial successful names", async () => {
    mockFetch.mockImplementation((url) =>
      Promise.resolve({
        ok: true,
        json: vi.fn().mockResolvedValue(
          url.includes("/timeline?")
            ? {
                records: [
                  {
                    id: "initial-job",
                    type: "Job",
                    attempt: 1,
                    previousAttempts: [],
                  },
                ],
              }
            : {
                value: [
                  {
                    name: "spec-gen-sdk-artifact",
                    source: "initial-job",
                    resource: { downloadUrl: "https://dev.azure.com/spec-gen" },
                  },
                  {
                    name: "packages",
                    source: "initial-job",
                    resource: { downloadUrl: "https://dev.azure.com/packages" },
                  },
                  {
                    name: "spec-gen-sdk-artifact-FailedAttempt3",
                    resource: { downloadUrl: "https://dev.azure.com/spec-gen-3" },
                  },
                  {
                    name: "packages-FailedAttempt3",
                    resource: { downloadUrl: "https://dev.azure.com/packages-3" },
                  },
                ],
              },
        ),
      }),
    );

    const resolution = await resolveAzurePipelineArtifactPair({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactNames: ["spec-gen-sdk-artifact", "packages"],
      core: mockCore,
    });

    expect(resolution).toMatchObject({
      status: "found",
      artifacts: [
        { artifactName: "spec-gen-sdk-artifact-FailedAttempt3" },
        { artifactName: "packages-FailedAttempt3" },
      ],
    });
  });

  it("maps retry artifacts without a suffix to their real successful attempt", async () => {
    mockFetch.mockImplementation((url) =>
      Promise.resolve({
        ok: true,
        json: vi.fn().mockResolvedValue(
          url.includes("/timeline?")
            ? {
                records: [
                  {
                    id: "successful-retry-job",
                    type: "Job",
                    attempt: 2,
                    previousAttempts: [
                      {
                        attempt: 1,
                        recordId: "failed-initial-job",
                      },
                    ],
                  },
                ],
              }
            : {
                value: [
                  {
                    name: "spec-gen-sdk-artifact-FailedAttempt1",
                    source: "failed-initial-job",
                    resource: { downloadUrl: "https://dev.azure.com/spec-gen-1" },
                  },
                  {
                    name: "packages-FailedAttempt1",
                    source: "failed-initial-job",
                    resource: { downloadUrl: "https://dev.azure.com/packages-1" },
                  },
                  {
                    name: "spec-gen-sdk-artifact",
                    source: "successful-retry-job",
                    resource: { downloadUrl: "https://dev.azure.com/spec-gen" },
                  },
                  {
                    name: "packages",
                    source: "successful-retry-job",
                    resource: { downloadUrl: "https://dev.azure.com/packages" },
                  },
                ],
              },
        ),
      }),
    );

    const resolution = await resolveAzurePipelineArtifactPair({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactNames: ["spec-gen-sdk-artifact", "packages"],
      core: mockCore,
    });

    expect(resolution).toMatchObject({
      status: "found",
      artifacts: [{ artifactName: "spec-gen-sdk-artifact" }, { artifactName: "packages" }],
    });
  });

  it("returns the newest manifest when no packages artifact shares its attempt", async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: vi.fn().mockResolvedValue({
        value: [
          {
            name: "spec-gen-sdk-artifact-FailedAttempt3",
            resource: { downloadUrl: "https://dev.azure.com/spec-gen-3" },
          },
          {
            name: "packages-FailedAttempt2",
            resource: { downloadUrl: "https://dev.azure.com/packages-2" },
          },
        ],
      }),
    });

    const resolution = await resolveAzurePipelineArtifactPair({
      ado_build_id: inputs.ado_build_id,
      ado_project_url: inputs.ado_project_url,
      artifactNames: ["spec-gen-sdk-artifact", "packages"],
      core: mockCore,
    });

    expect(resolution).toMatchObject({
      status: "first-only",
      artifact: { artifactName: "spec-gen-sdk-artifact-FailedAttempt3" },
    });
  });

  it("rejects malformed metadata in the resolution primitive", async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: vi.fn().mockResolvedValue({ resource: { downloadUrl: "not a URL" } }),
    });

    await expect(resolveAzurePipelineArtifact(inputs)).rejects.toThrow("Invalid download URL");
  });

  it("enforces Content-Length before reading a resolved artifact file", async () => {
    mockFetch.mockResolvedValue(
      new Response("12345", {
        status: 200,
        headers: { "Content-Length": "5" },
      }),
    );
    await expect(
      downloadAzurePipelineArtifactFile({
        artifact: {
          artifactName: "spec-gen-sdk-artifact",
          downloadUrl: "https://dev.azure.com/download",
          headers: { "Content-Type": "application/json" },
        },
        artifactFileName: "large.patch",
        maxBytes: 4,
      }),
    ).rejects.toThrow("exceeds 4 bytes");
  });

  it("downloads one archive with format=zip and accepts the exact byte limit", async () => {
    const archive = new Uint8Array([1, 2, 3, 4]);
    mockFetch.mockResolvedValue(
      new Response(archive, {
        status: 200,
        headers: { "Content-Length": String(archive.byteLength) },
      }),
    );

    await expect(
      downloadAzurePipelineArtifactArchive({
        artifact: {
          artifactName: "spec-gen-sdk-artifact",
          downloadUrl: "https://dev.azure.com/download?format=file&subPath=/old",
          headers: { "Content-Type": "application/json" },
        },
        maxBytes: archive.byteLength,
      }),
    ).resolves.toEqual(archive);
    expect(mockFetch.mock.calls[0][0]).toBe("https://dev.azure.com/download?format=zip");
  });

  it("rejects archive Content-Length and streamed bytes above the limit", async () => {
    mockFetch.mockResolvedValueOnce(
      new Response(new Uint8Array(5), {
        status: 200,
        headers: { "Content-Length": "5" },
      }),
    );
    await expect(
      downloadAzurePipelineArtifactArchive({
        artifact: {
          artifactName: "spec-gen-sdk-artifact",
          downloadUrl: "https://dev.azure.com/download",
          headers: {},
        },
        maxBytes: 4,
      }),
    ).rejects.toThrow("exceeds 4 bytes");

    mockFetch.mockResolvedValueOnce(new Response(new Uint8Array(5), { status: 200 }));
    await expect(
      downloadAzurePipelineArtifactArchive({
        artifact: {
          artifactName: "spec-gen-sdk-artifact",
          downloadUrl: "https://dev.azure.com/download",
          headers: {},
        },
        maxBytes: 4,
      }),
    ).rejects.toThrow("exceeds 4 bytes");
  });
});

describe("getAdoBuildInfoFromUrl function", () => {
  // Reset mocks before each test
  beforeEach(() => {
    vi.resetAllMocks();
  });

  it("should extract project URL and build ID from a valid URL", () => {
    const buildUrl = "https://dev.azure.com/azure-sdk/_build/results?buildId=12345&view=logs";
    const result = getAdoBuildInfoFromUrl(buildUrl);

    expect(result).toEqual({
      projectUrl: "https://dev.azure.com/azure-sdk",
      buildId: "12345",
    });
  });

  it("should extract build ID when it's not the first parameter", () => {
    const buildUrl = "https://dev.azure.com/azure-sdk/_build/results?view=logs&buildId=54321";
    const result = getAdoBuildInfoFromUrl(buildUrl);

    expect(result).toEqual({
      projectUrl: "https://dev.azure.com/azure-sdk",
      buildId: "54321",
    });
  });

  it("should throw error when URL format is invalid", () => {
    const invalidUrl = "https://dev.azure.com/azure-sdk/wrong-format";

    expect(() => {
      getAdoBuildInfoFromUrl(invalidUrl);
    }).toThrow("Could not extract build ID or project URL from the URL");
  });

  it("should throw error when buildId is missing", () => {
    const invalidUrl = "https://dev.azure.com/azure-sdk/_build/results?view=logs";

    expect(() => {
      getAdoBuildInfoFromUrl(invalidUrl);
    }).toThrow("Could not extract build ID or project URL from the URL");
  });
});

describe("fetchFailedArtifact function", () => {
  const defaultParams = {
    ado_build_id: "12345",
    ado_project_url: "https://dev.azure.com/testorg/testproject",
    artifactName: "spec-gen-sdk-artifact",
    core: mockCore,
    retryOptions: {},
  };

  // Reset mocks before each test
  beforeEach(() => {
    vi.resetAllMocks();
  });

  it("should use the provided headers when making requests", async () => {
    const customHeaders = {
      "Content-Type": "application/json",
      Authorization: "Bearer test-token",
      "Custom-Header": "test-value",
    };

    // Setup mock responses
    const mockListResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        value: [
          {
            name: "spec-gen-sdk-artifact-FailedAttempt1",
            resource: { downloadUrl: "https://example.com/download1" },
          },
        ],
      }),
      status: 200,
      statusText: "OK",
    };
    const mockSelectedArtifactResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        name: "spec-gen-sdk-artifact-FailedAttempt1",
        resource: { downloadUrl: "https://example.com/download1" },
      }),
      status: 200,
      statusText: "OK",
    };

    // Setup fetch with a spy to capture the headers
    mockFetch.mockImplementation((url, options) => {
      // Verify that the custom headers are included in all requests
      expect(options?.headers).toEqual(customHeaders);
      return Promise.resolve(
        url.includes("artifactName=") ? mockSelectedArtifactResponse : mockListResponse,
      );
    });

    // Call the function with custom headers
    const response = await fetchFailedArtifact({
      ...defaultParams,
      headers: customHeaders,
    });

    await expect(response.json()).resolves.toMatchObject({
      name: "spec-gen-sdk-artifact-FailedAttempt1",
      resource: { downloadUrl: "https://example.com/download1" },
    });

    // Verify fetch was called with custom headers
    expect(global.fetch).toHaveBeenCalledWith(
      expect.any(String),
      expect.objectContaining({
        headers: customHeaders,
      }),
    );
    expect(mockFetch).toHaveBeenCalledTimes(2);
  });

  it("should fetch the failed artifact successfully", async () => {
    // Setup mock responses
    // First call to list artifacts
    const mockArtifacts = {
      value: [
        {
          name: "spec-gen-sdk-artifact-FailedAttempt2",
          resource: { downloadUrl: "https://example.com/download1" },
        },
        {
          name: "spec-gen-sdk-artifact-FailedAttempt1",
          resource: { downloadUrl: "https://example.com/download2" },
        },
        {
          name: "other-artifact",
          resource: { downloadUrl: "https://example.com/download3" },
        },
      ],
    };

    // Mock responses for API calls
    const mockListResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue(mockArtifacts),
      status: 200,
      statusText: "OK",
    };
    const mockSelectedArtifactResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue(mockArtifacts.value[0]),
      status: 200,
      statusText: "OK",
    };

    mockFetch
      .mockResolvedValueOnce(mockListResponse)
      .mockResolvedValueOnce(mockSelectedArtifactResponse);

    // Call the function
    const response = await fetchFailedArtifact(defaultParams);

    await expect(response.json()).resolves.toMatchObject({
      name: "spec-gen-sdk-artifact-FailedAttempt2",
      resource: { downloadUrl: "https://example.com/download1" },
    });
    expect(mockFetch).toHaveBeenCalledTimes(2);
  });

  it("prefers the exact artifact over matching failed artifacts", async () => {
    const mockArtifacts = {
      value: [
        {
          name: "spec-gen-sdk-artifact-FailedAttempt9",
          resource: { downloadUrl: "https://example.com/failed" },
        },
        {
          name: "spec-gen-sdk-artifact",
          resource: { downloadUrl: "https://example.com/exact" },
        },
      ],
    };
    mockFetch.mockResolvedValueOnce({
      ok: true,
      json: vi.fn().mockResolvedValue(mockArtifacts),
      status: 200,
      statusText: "OK",
    });
    mockFetch.mockResolvedValueOnce({
      ok: true,
      json: vi.fn().mockResolvedValue(mockArtifacts.value[1]),
      status: 200,
      statusText: "OK",
    });

    const response = await fetchFailedArtifact(defaultParams);
    await expect(response.json()).resolves.toMatchObject({
      name: "spec-gen-sdk-artifact",
      resource: { downloadUrl: "https://example.com/exact" },
    });
    expect(mockFetch).toHaveBeenCalledTimes(2);
  });

  it("should return 404 when no matching artifacts are found", async () => {
    // Mock response with no matching artifacts
    const mockListResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        value: [
          {
            name: "other-artifact-1",
            resource: { downloadUrl: "https://example.com/download1" },
          },
          {
            name: "other-artifact-2",
            resource: { downloadUrl: "https://example.com/download2" },
          },
        ],
      }),
      status: 200,
      statusText: "OK",
    };
    mockFetch.mockResolvedValue(mockListResponse);

    // Call the function and expect it to return a 404 response
    const response = await fetchFailedArtifact(defaultParams);
    expect(response.ok).toBe(false);
    expect(response.status).toBe(404);
    expect(response.statusText).toBe(
      `No artifacts found with name containing ${defaultParams.artifactName}`,
    );
  });

  it("should throw an error when listing artifacts fails", async () => {
    // Mock a failed response
    const mockErrorResponse = {
      ok: false,
      status: 500,
      statusText: "Internal Server Error",
    };

    mockFetch.mockResolvedValue(mockErrorResponse);

    // Call the function and expect it to throw
    await expect(fetchFailedArtifact(defaultParams)).rejects.toThrow(
      `Failed to fetch artifacts: 500, Internal Server Error`,
    );
  });

  it("should sort artifacts in descending order and select the first one", async () => {
    // Mock response with artifacts in unsorted order
    const mockListResponse = {
      ok: true,
      json: vi.fn().mockResolvedValue({
        value: [
          {
            name: "spec-gen-sdk-artifact-FailedAttempt1",
            resource: { downloadUrl: "https://example.com/download1" },
          },
          {
            name: "spec-gen-sdk-artifact-FailedAttempt3",
            resource: { downloadUrl: "https://example.com/download3" },
          },
          {
            name: "spec-gen-sdk-artifact-FailedAttempt2",
            resource: { downloadUrl: "https://example.com/download2" },
          },
        ],
      }),
      status: 200,
      statusText: "OK",
    };
    const selectedArtifact = {
      name: "spec-gen-sdk-artifact-FailedAttempt3",
      resource: { downloadUrl: "https://example.com/download3" },
    };

    mockFetch.mockResolvedValueOnce(mockListResponse).mockResolvedValueOnce({
      ok: true,
      json: vi.fn().mockResolvedValue(selectedArtifact),
      status: 200,
      statusText: "OK",
    });

    // Call the function
    const response = await fetchFailedArtifact(defaultParams);

    await expect(response.json()).resolves.toMatchObject({
      name: "spec-gen-sdk-artifact-FailedAttempt3",
      resource: { downloadUrl: "https://example.com/download3" },
    });
    expect(mockFetch).toHaveBeenCalledTimes(2);
  });
});

describe("downloadLatestRunArtifactText", () => {
  const artifact = (id: number, overrides: Record<string, unknown> = {}) => ({
    id,
    name: "report",
    expired: false,
    size_in_bytes: 10,
    created_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-01T00:00:00Z",
    ...overrides,
  });

  function download(
    artifacts: ReturnType<typeof artifact>[],
    data: unknown = new TextEncoder().encode("{}"),
    minCreatedAtMs?: number,
  ) {
    const github = createMockGithub();
    github.rest.actions.downloadArtifact.mockResolvedValue({ data });
    const listRunArtifacts = vi.fn(() => Promise.resolve(artifacts));
    const result = downloadLatestRunArtifactText({
      github,
      core: mockCore,
      owner: "o",
      repo: "r",
      runId: 1,
      artifactName: "report",
      maxBytes: 16,
      listRunArtifacts,
      minCreatedAtMs,
    });
    return { github, listRunArtifacts, result };
  }

  beforeEach(() => {
    vi.resetAllMocks();
  });

  it("returns undefined without downloading when no matching artifact exists", async () => {
    const { github, result } = download([
      artifact(1, { name: "other" }),
      artifact(2, { expired: true }),
    ]);

    await expect(result).resolves.toBeUndefined();
    expect(github.rest.actions.downloadArtifact).not.toHaveBeenCalled();
  });

  it("downloads the most recent artifact created at or after minCreatedAtMs", async () => {
    const { github, result } = download(
      [
        artifact(1, { created_at: "2025-12-31T00:00:00Z", updated_at: "2026-02-01T00:00:00Z" }),
        artifact(2, { updated_at: "2026-01-02T00:00:00Z" }),
        artifact(3),
      ],
      new TextEncoder().encode('{"ok":true}'),
      Date.parse("2026-01-01T00:00:00Z"),
    );

    await expect(result).resolves.toBe('{"ok":true}');
    expect(github.rest.actions.downloadArtifact).toHaveBeenCalledTimes(1);
    expect(github.rest.actions.downloadArtifact).toHaveBeenCalledWith(
      expect.objectContaining({ artifact_id: 2, request: { parseSuccessResponseBody: false } }),
    );
  });

  it("rejects artifacts whose metadata or payload exceeds maxBytes", async () => {
    const tooLargeMetadata = download([artifact(1, { size_in_bytes: 17 })]);
    await expect(tooLargeMetadata.result).rejects.toThrow("exceeds maximum size of 16 bytes");
    expect(tooLargeMetadata.github.rest.actions.downloadArtifact).not.toHaveBeenCalled();

    await expect(download([artifact(1)], new Uint8Array(17)).result).rejects.toThrow(
      "exceeds maximum size of 16 bytes",
    );
  });

  it("reads streamed payloads within the limit", async () => {
    const stream = (text: string) => new Response(text).body;

    await expect(download([artifact(1)], stream("streamed")).result).resolves.toBe("streamed");
    await expect(download([artifact(1)], stream("x".repeat(17))).result).rejects.toThrow();
  });

  it("rejects unexpected payload types and invalid UTF-8", async () => {
    await expect(download([artifact(1)], "text").result).rejects.toThrow(
      "Unexpected download payload",
    );
    await expect(download([artifact(1)], new Uint8Array([0xff])).result).rejects.toThrow();
  });
});
