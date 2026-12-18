using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

/** The item envelope. Each kind's own fields sit next to these fields, with no data wrapper. */
model SessionItemBase {
  /** The item kind. Clients must accept unknown kinds. */
  kind: string;

  /** The item identifier. An answer to a waiting item names it by this ID. */
  id: string;

  /** The item's state. Every kind uses the same values. */
  status: SessionItemStatus;

  /** The turn that contains the item. */
  turn_id: string;

  /** The child agent that made the item, or null for the root agent. A subagent tool call names the child it acts on in child_subagent_id instead. */
  subagent_id: string | null;

  /** Creation time as an ISO 8601 timestamp. */
  created_at: utcDateTime;

  /** Completion time as an ISO 8601 timestamp, or null until the item is final. */
  completed_at: utcDateTime | null;
}

/** Item states. Every kind uses the same values. Clients must accept unknown values. */
union SessionItemStatus {
  string,

  /** The item is running or streaming. */
  in_progress: "in_progress",

  /** The item waits for the caller. It is in the Session's required_actions, and the Session is requires_action. */
  waiting: "waiting",

  /** The item ended normally. For an approval, this includes a denial; the answer is in decision. */
  completed: "completed",

  /** The item ended with an error. */
  failed: "failed",

  /** The item stopped before it ended: a cancellation, a timeout, or the end of its turn. */
  incomplete: "incomplete",
}

/** One saved record of a Session: an input, a reply, a reasoning summary, a tool call, or a request to the caller. Clients must accept unknown kinds and fields. */
@discriminated(#{ envelope: "none", discriminatorPropertyName: "kind" })
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
union SessionItem extends SessionItemBase {
  `user.message`: SessionUserMessageItem,
  `assistant.message`: SessionAssistantMessageItem,
  `assistant.reasoning`: SessionAssistantReasoningItem,
  `tool.call`: SessionToolCallItem,
  `approval.request`: SessionApprovalRequestItem,
  `elicitation.request`: SessionElicitationRequestItem,
  SessionUnknownItem,
}

/** An item whose kind the client does not yet know. Its envelope is still readable. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "The fallback shares the item envelope with the known variants."
model SessionUnknownItem extends SessionItemBase {
  /** A new kind, never a malformed instance of a known kind. */
  @extension(
    "not",
    #{
      `enum`: #[
        "user.message",
        "assistant.message",
        "assistant.reasoning",
        "tool.call",
        "approval.request",
        "elicitation.request"
      ],
    }
  )
  kind: string;
}

/** Common discriminator for typed content blocks. */
model SessionContentBlockBase {
  /** The block kind, which is a media type such as text. Clients must accept unknown block kinds. */
  kind: string;
}

/** One piece of content of one kind. Text is the only block kind at launch. A long text is one block that can stream as many deltas. */
@discriminated(#{ envelope: "none", discriminatorPropertyName: "kind" })
union SessionContentBlock extends SessionContentBlockBase {
  text: SessionTextBlock,
  SessionUnknownContentBlock,
}

/** A block or delta that the client does not yet know how to render. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "The fallback shares the block discriminator with the known variants."
model SessionUnknownContentBlock extends SessionContentBlockBase {
  /** A block kind other than text. */
  @extension("not", #{ `const`: "text" })
  kind: string;
}

/** A text block. Structured data is sent as JSON text in a text block. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@example(#{ kind: "text", text: "README.md\n" })
model SessionTextBlock extends SessionContentBlockBase {
  /** The block kind. */
  kind: "text";

  /** The text. */
  text: string;
}

/** The input that a user or client sent. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@example(#{
  kind: "user.message",
  id: "item_U",
  status: "completed",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:00Z"),
  completed_at: utcDateTime.fromISO("2026-12-16T10:00:00Z"),
  content: #[#{ kind: "text", text: "Summarize the README" }],
})
model SessionUserMessageItem extends SessionItemBase {
  /** The item kind. */
  kind: "user.message";

  /** The message content as typed blocks. */
  content: SessionContentBlock[];
}

/** A reply from the model. Its text streams in agent.session.turn.message.delta events; this item is the source of truth. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@example(#{
  kind: "assistant.message",
  id: "item_M",
  status: "completed",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:04Z"),
  completed_at: utcDateTime.fromISO("2026-12-16T10:00:06Z"),
  phase: "final_answer",
  content: #[
    #{
      kind: "text",
      text: "The README explains how to build and test the project.",
    }
  ],
})
model SessionAssistantMessageItem extends SessionItemBase {
  /** The item kind. */
  kind: "assistant.message";

  /** The reply as typed blocks. Today Firefly sends one text block for each message; clients must accept more than one. */
  content: SessionContentBlock[];

  /** Whether the reply is a step or the final answer. */
  phase?: SessionMessagePhase;
}

/** The purpose of an assistant message. */
union SessionMessagePhase {
  string,

  /** A step, such as progress or explanatory text. */
  commentary: "commentary",

  /** A final answer. */
  final_answer: "final_answer",
}

/** A summary of the model's reasoning, the same as the summary of an OpenAI reasoning item. Raw and encrypted reasoning are never sent. A model with no reasoning makes none. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@example(#{
  kind: "assistant.reasoning",
  id: "item_R",
  status: "completed",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:01Z"),
  completed_at: utcDateTime.fromISO("2026-12-16T10:00:03Z"),
  summary: #[#{ kind: "text", text: "Read README.md, then summarize it." }],
})
model SessionAssistantReasoningItem extends SessionItemBase {
  /** The item kind. */
  kind: "assistant.reasoning";

  /** The summary as typed blocks. Today Firefly sends one text block for each summary; clients must accept more than one. */
  summary: SessionContentBlock[];
}

/** Where a called tool comes from. Clients show a default card with the tool name, arguments, and output text for an unknown value. */
union SessionToolType {
  string,

  /** A function the customer declares. The client runs it and sends the result. */
  function: "function",

  /** A tool on an MCP server the customer declares. */
  mcp: "mcp",

  /** A tool that comes with every managed agent and is not declared, such as bash, view, edit, grep, skill, or a subagent tool. Firefly runs it. */
  builtin: "builtin",

  /** The Foundry hosted web search tool. */
  web_search: "web_search",

  /** The Foundry hosted code interpreter tool. */
  code_interpreter: "code_interpreter",

  /** The Foundry hosted file search tool. */
  file_search: "file_search",

  /** A Foundry hosted OpenAPI tool. */
  openapi: "openapi",
}

/** The called tool. For declared tools, type selects the client card; for builtin tools, name does. */
@example(#{ type: "mcp", name: "microsoft_docs_search", server_label: "learn" })
model SessionTool {
  /** Where the tool comes from. A hosted tool uses the type of its entry in agent_definition.tools. */
  type: SessionToolType;

  /** The function, MCP tool, hosted operation, or builtin tool called. Builtins include skill, create_subagent, list_subagents, send_subagent_message, and receive_subagent_message. */
  name: string;

  /** The label the customer gave the declared tool in agent_definition.tools: its server_label for MCP, its name for OpenAPI or another named hosted tool, otherwise its type. Absent for function and builtin tools. */
  server_label?: string;
}

/** Item failure categories. Clients must accept unknown values. */
union SessionItemErrorCode {
  string,

  /** The tool reported an error. */
  tool_error: "tool_error",

  /** The caller denied the approval for the call. */
  denied: "denied",

  /** No approval for the call arrived in time. */
  approval_timeout: "approval_timeout",

  /** A sign-in that the call needs did not complete. */
  sign_in_required: "sign_in_required",
}

/** Why an item failed. */
model SessionItemError {
  /** A machine-readable failure category. */
  code: SessionItemErrorCode;

  /** A customer-safe explanation. */
  message: string;
}

/** Every tool call: builtin, hosted, MCP, and customer function, including subagent operations and skill loads. Only a customer function waits for the caller; while an approval or sign-in for the call waits, the call stays in_progress. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@example(#{
  kind: "tool.call",
  id: "item_A",
  status: "completed",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:01Z"),
  completed_at: utcDateTime.fromISO("2026-12-16T10:00:02Z"),
  tool: #{ type: "builtin", name: "bash" },
  arguments: #{ command: "ls" },
  output: #[#{ kind: "text", text: "README.md\n" }],
  exit_code: 0,
})
@example(#{
  kind: "tool.call",
  id: "item_shell",
  status: "in_progress",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:02Z"),
  completed_at: null,
  tool: #{ type: "builtin", name: "bash" },
  arguments: #{ command: "npm test", mode: "async", shellId: "job" },
})
@example(#{
  kind: "tool.call",
  id: "item_F",
  status: "waiting",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:03Z"),
  completed_at: null,
  tool: #{ type: "function", name: "get_weather" },
  arguments: #{ city: "Paris" },
})
@example(#{
  kind: "tool.call",
  id: "item_W",
  status: "completed",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:04Z"),
  completed_at: utcDateTime.fromISO("2026-12-16T10:00:05Z"),
  tool: #{ type: "web_search", name: "web_search", server_label: "web_search" },
  arguments: #{ query: "Firefly release notes" },
  output: #[#{ kind: "text", text: "Firefly 1.2 adds approvals." }],
})
@example(#{
  kind: "tool.call",
  id: "item_D",
  status: "failed",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:06Z"),
  completed_at: utcDateTime.fromISO("2026-12-16T10:00:09Z"),
  tool: #{ type: "mcp", name: "microsoft_docs_search", server_label: "learn" },
  arguments: #{ query: "AKS pod budget" },
  error: #{ code: "denied", message: "not now" },
})
@example(#{
  kind: "tool.call",
  id: "item_S",
  status: "completed",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:10Z"),
  completed_at: utcDateTime.fromISO("2026-12-16T10:00:10Z"),
  tool: #{ type: "builtin", name: "create_subagent" },
  child_subagent_id: "sub_1",
  arguments: #{
    agent_type: "explore",
    name: "scan",
    prompt: "Find every TODO in src/",
    background: true,
  },
  output: #[],
})
model SessionToolCallItem extends SessionItemBase {
  /** The item kind. */
  kind: "tool.call";

  /** The called tool. */
  tool: SessionTool;

  /**
   * The tool's input, with its original keys. A background bash call keeps mode and shellId
   * in arguments. A skill load includes only the skill name under skill, not the skill body.
   * A call with no arguments uses an empty object.
   */
  arguments: Record<unknown>;

  /** The output as typed blocks, present when the call completed. It can be empty, such as for a background subagent. */
  output?: SessionContentBlock[];

  /** Why the call failed, present when the status is failed. */
  error?: SessionItemError;

  /** The process exit code of a shell call. The result is recorded on the item, not sent as a separate shell event. A nonzero code does not by itself mean the call failed. */
  exit_code?: int32;

  /** The child agent that a subagent tool call acts on. Items that the child itself makes carry its ID in subagent_id. */
  child_subagent_id?: string;
}

/** Common discriminator for what an approval or elicitation is about. */
model SessionRequestSubjectBase {
  /** What the subject is. When the subject is an item, this is the item's kind. Clients must accept unknown values. */
  kind: string;
}

/** An approval targets a tool call at launch. An unfamiliar subject is shown using the approval message. */
@discriminated(#{ envelope: "none", discriminatorPropertyName: "kind" })
union SessionApprovalSubject extends SessionRequestSubjectBase {
  `tool.call`: SessionApprovalToolCallSubject,
  SessionUnknownApprovalSubject,
}

/** The tool call waiting for the caller's approval. */
model SessionApprovalToolCallSubject is SessionToolCallSubject;

/** An unfamiliar approval subject. The question is still in the approval message. */
model SessionUnknownApprovalSubject is SessionUnknownRequestSubject;

/** An elicitation can refer to an item or to a server that requires sign-in before any call. */
@discriminated(#{ envelope: "none", discriminatorPropertyName: "kind" })
union SessionRequestSubject extends SessionRequestSubjectBase {
  `tool.call`: SessionToolCallSubject,
  `mcp.server`: SessionMcpServerSubject,
  SessionUnknownRequestSubject,
}

/** A subject the client does not yet know. Show the request's message. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "The fallback shares the subject discriminator with the known variants."
model SessionUnknownRequestSubject extends SessionRequestSubjectBase {
  /** A subject kind other than a tool call or MCP server. */
  @extension("not", #{ `enum`: #["tool.call", "mcp.server"] })
  kind: string;
}

/** A tool.call item that needs an approval or a sign-in. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionToolCallSubject extends SessionRequestSubjectBase {
  /** The subject kind. */
  kind: "tool.call";

  /** The tool.call item. */
  item_id: string;
}

/** An MCP server that needs a sign-in before any call, or that asks the user for input. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionMcpServerSubject extends SessionRequestSubjectBase {
  /** The subject kind. */
  kind: "mcp.server";

  /** The customer's label for the MCP server in agent_definition.tools. */
  server_label: string;
}

/** The caller's answer to an approval. */
model SessionApprovalDecision {
  /** Whether the caller allowed the action. */
  approved: boolean;

  /** The caller's reason. The model gets the reason for a denial. */
  reason?: string;
}

/** A yes or no question that only the caller can answer, such as whether a tool can run. Each approval is its own item, and the turn continues when every waiting item has an answer. A denial or a timeout fails the tool call with denied or approval_timeout. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@example(#{
  kind: "approval.request",
  id: "item_B",
  status: "waiting",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:07Z"),
  completed_at: null,
  message: "Allow microsoft_docs_search on learn?",
  subject: #{ kind: "tool.call", item_id: "item_A" },
})
@example(#{
  kind: "approval.request",
  id: "item_B",
  status: "completed",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:07Z"),
  completed_at: utcDateTime.fromISO("2026-12-16T10:00:09Z"),
  message: "Allow microsoft_docs_search on learn?",
  subject: #{ kind: "tool.call", item_id: "item_A" },
  decision: #{ approved: false, reason: "not now" },
})
model SessionApprovalRequestItem extends SessionItemBase {
  /** The item kind. */
  kind: "approval.request";

  /** The question to show with Allow and Deny. A client that does not know the subject kind shows this message. */
  message: string;

  /** What needs approval. Only tool.call exists at launch. */
  subject: SessionApprovalSubject;

  /** The caller's answer, present once answered. */
  decision?: SessionApprovalDecision;
}

/** How the user answers an elicitation. Clients must accept unknown values. */
union SessionElicitationMode {
  string,

  /** The user opens a link, such as a sign-in page, then answers. */
  url: "url",

  /** The user fills a form. Reserved; not sent at launch. */
  form: "form",
}

/** The user's answer to an elicitation. */
union SessionElicitationAction {
  string,

  /** The user did what was asked. For a sign-in, the user signed in. */
  accept: "accept",

  /** The user declined. */
  decline: "decline",

  /** The user dismissed the request without choosing. */
  cancel: "cancel",
}

// The input event spreads the answer's fields, not its model-level constraints.
const SessionElicitationContentRules = #{
  content: #{ properties: #{ action: #{ `const`: "accept" } } },
};

/** The caller's answer to an elicitation. */
@extension("dependentSchemas", SessionElicitationContentRules)
model SessionElicitationAnswer {
  /** The user's answer. */
  action: SessionElicitationAction;

  /** The form values, only for accept in form mode. Keys are the form's own. */
  content?: Record<unknown>;
}

/** Sign in at a link, or fill a form (reserved). Without elicitation: "url" at Session creation, a sign-in is immediately incomplete. The link is still available for a later turn. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@extension("if", #{ properties: #{ mode: #{ `const`: "url" } } })
@extension(
  "then",
  #{
    required: #["subject", "url"],
    not: #{ required: #["requested_schema"] },
    properties: #{ response: #{ not: #{ required: #["content"] } } },
  }
)
@extension(
  "else",
  #{
    `if`: #{ properties: #{ mode: #{ `const`: "form" } } },
    then: #{ required: #["requested_schema"], not: #{ required: #["url"] } },
  }
)
@example(#{
  kind: "elicitation.request",
  id: "item_C",
  status: "waiting",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:11Z"),
  completed_at: null,
  mode: "url",
  subject: #{ kind: "tool.call", item_id: "item_G" },
  message: "Sign in to github to use its tools.",
  url: "https://login.example/consent",
})
@example(#{
  kind: "elicitation.request",
  id: "item_E",
  status: "completed",
  turn_id: "turn_1",
  subagent_id: null,
  created_at: utcDateTime.fromISO("2026-12-16T10:00:12Z"),
  completed_at: utcDateTime.fromISO("2026-12-16T10:00:20Z"),
  mode: "form",
  subject: #{ kind: "mcp.server", server_label: "deploy" },
  message: "Pick a region",
  requested_schema: #{
    type: "object",
    properties: #{
      region: #{ type: "string", `enum`: #["westus2", "eastus"] },
    },
    required: #["region"],
  },
  response: #{ action: "accept", content: #{ region: "westus2" } },
})
model SessionElicitationRequestItem extends SessionItemBase {
  /** The item kind. */
  kind: "elicitation.request";

  /** How the user answers. */
  mode: SessionElicitationMode;

  /** The tool call or MCP server that needs sign-in. Required in url mode. A form can have no subject. */
  subject?: SessionRequestSubject;

  /** The text to show the user. */
  message: string;

  /** The link for the user to open. Required only in url mode. */
  url?: url;

  /** The form's JSON Schema. Required only in form mode. Keys are the server's own. */
  requested_schema?: Record<unknown>;

  /** The caller's answer, present once answered. */
  response?: SessionElicitationAnswer;
}
