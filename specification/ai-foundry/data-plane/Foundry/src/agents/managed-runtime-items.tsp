using TypeSpec.OpenAPI;

namespace Azure.AI.Projects;

/** Firefly's saved-item envelope. Resource metadata may be absent on older stored items. */
model SessionItemBase {
  /** The item discriminator. */
  type: string;

  /** The stable item identifier. */
  id: string;

  /** The resource kind, when returned. */
  object?: "agent.session.item";

  /** The owning Session, when returned. */
  session_id?: string;

  /** The containing turn, not the target turn of a subagent call. */
  turn_id: string;

  /** The child that ran or received the item, or null for the root. A task's child link is child_subagent_id instead. */
  subagent_id?: string | null;

  /** Creation time as Unix seconds. */
  @encode("unixTimestamp", int64)
  created_at: utcDateTime;

  /** Completion time as Unix seconds, when returned, or null before completion. */
  @encode("unixTimestamp", int64)
  completed_at?: utcDateTime | null;

  /** The item's current state. Tool calls are completed in place. */
  status: SessionItemStatus;
}

/** States of a saved message or tool execution. */
union SessionItemStatus {
  string,

  /** The item is being produced or executed. */
  in_progress: "in_progress",

  /** A caller-run function is waiting for its result. */
  waiting: "waiting",

  /** The item completed successfully. */
  completed: "completed",

  /** The turn ended before the item completed. */
  incomplete: "incomplete",

  /** The item failed. */
  failed: "failed",
}

/** Four current item kinds and older shapes returned as stored until their Sessions expire. Clients must ignore unknown item types and fields. */
@discriminated(#{ envelope: "none", discriminatorPropertyName: "type" })
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
union SessionItem extends SessionItemBase {
  `user.message`: SessionUserMessageItem,
  `copilot.assistant.message`: SessionCopilotAssistantMessageItem,
  `copilot.assistant.reasoning`: SessionCopilotAssistantReasoningItem,
  `copilot.tool.execution`: SessionCopilotToolExecutionItem,
  message: SessionMessageItem,
  reasoning: SessionReasoningItem,
  function_call: SessionFunctionCallItem,
  function_call_output: SessionFunctionCallOutputItem,
  mcp_call: SessionMcpCallItem,
  command_execution: SessionCommandExecutionItem,
  tool_call: SessionLegacyToolCallItem,
  subagent_call: SessionSubagentCallItem,
  create_subagent_call: SessionCreateSubagentCallItem,
  send_subagent_input_call: SessionSendSubagentInputCallItem,
  wait_for_subagents_call: SessionWaitForSubagentsCallItem,
  agent_message: SessionAgentMessageItem,
  task_call: SessionTaskCallItem,
  read_agent_call: SessionReadAgentCallItem,
  write_agent_call: SessionWriteAgentCallItem,
  bash_call: SessionBashCallItem,
  read_bash_call: SessionReadBashCallItem,
  stop_bash_call: SessionStopBashCallItem,
  list_bash_call: SessionListBashCallItem,
  view_call: SessionViewCallItem,
  create_call: SessionCreateCallItem,
  edit_call: SessionEditCallItem,
  glob_call: SessionGlobCallItem,
  grep_call: SessionGrepCallItem,
  web_fetch_call: SessionWebFetchCallItem,
  todo_create_call: SessionTodoCreateCallItem,
  todo_update_call: SessionTodoUpdateCallItem,
  todo_list_call: SessionTodoListCallItem,
  todo_get_call: SessionTodoGetCallItem,
}

/** A user message saved by the service. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@example(#{
  type: "user.message",
  id: "item_input",
  turn_id: "turn_1",
  created_at: utcDateTime.fromISO("2026-11-05T18:00:00Z"),
  status: "completed",
  data: #{ content: "Summarize the release notes." },
})
model SessionUserMessageItem extends SessionItemBase {
  /** The item discriminator. */
  type: "user.message";

  /** The message text and retained file attachments. */
  data: SessionUserMessageData;
}

/** The native user-message payload. */
model SessionUserMessageData {
  /** The message text. */
  content: string;

  /** Public file references; internal file digests are not returned. */
  attachments?: SessionItemInputFile[];

  ...Record<unknown>;
}

/** A root assistant message, including commentary, or a child's final message. Split messages are joined into one saved item. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionCopilotAssistantMessageItem extends SessionItemBase {
  /** The item discriminator. */
  type: "copilot.assistant.message";

  /** The native message payload. */
  data: SessionCopilotAssistantMessageData;
}

/** Assistant message text and available Copilot metadata. Copied metadata may be omitted to meet item size limits. */
model SessionCopilotAssistantMessageData {
  /** The message text. */
  content: string;

  /** The Copilot message identifier, when retained. */
  messageId?: string;

  /** Whether the text is commentary or a final answer. */
  phase?: SessionMessagePhase;

  /** The model that produced the message. */
  `model`?: string;

  /** The output token count reported by Copilot. */
  outputTokens?: int64;

  /** Native tool requests, including their Copilot names and metadata. Arguments may be omitted; the execution item retains them. */
  toolRequests?: Record<unknown>[];

  ...Record<unknown>;
}

/** A provider-supplied reasoning summary, not raw reasoning. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionCopilotAssistantReasoningItem extends SessionItemBase {
  /** The item discriminator. */
  type: "copilot.assistant.reasoning";

  /** The native summary payload. */
  data: SessionCopilotAssistantReasoningData;
}

/** Reasoning-summary text and available Copilot metadata. */
model SessionCopilotAssistantReasoningData {
  /** The reasoning summary. */
  content: string;

  /** The Copilot reasoning identifier, when retained. */
  reasoningId?: string;

  /** The model that produced the summary. */
  `model`?: string;

  ...Record<unknown>;
}

/** One built-in, MCP, subagent, or caller-run function execution, updated in place with its result. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
@example(#{
  type: "copilot.tool.execution",
  id: "item_tool",
  turn_id: "turn_1",
  created_at: utcDateTime.fromISO("2026-11-05T18:00:01Z"),
  status: "waiting",
  data: #{
    toolCallId: "call_1",
    toolName: "fn-lookup_release",
    arguments: #{ version: "1.0" },
  },
})
@example(#{
  type: "copilot.tool.execution",
  id: "item_shell",
  turn_id: "turn_1",
  created_at: utcDateTime.fromISO("2026-11-05T18:00:02Z"),
  status: "completed",
  data: #{
    toolCallId: "call_2",
    toolName: "bash",
    arguments: #{ command: "pwd", description: "Show the working directory" },
    success: true,
    result: #{ content: "/workspace" },
    shellExecution: #{ exitCode: 0 },
  },
})
model SessionCopilotToolExecutionItem extends SessionItemBase {
  /** The item discriminator. */
  type: "copilot.tool.execution";

  /** The child started by a task call, or null when no child was linked. This is not the child executing the item. */
  child_subagent_id?: string | null;

  /** Native Copilot start fields and, once ended, completion fields. */
  data: SessionCopilotToolExecutionData;
}

/** Native start and completion data after Firefly's field filtering. Additional native fields retain their names and values. */
model SessionCopilotToolExecutionData {
  /** The tool call identifier, also used to answer a caller-run function. */
  toolCallId: string;

  /** Copilot's tool name, such as bash, task, read_agent, an MCP tool, or a caller function's fn- runtime name. */
  toolName: string;

  /** The model's tool arguments, unchanged. */
  arguments: Record<unknown>;

  /** The configured MCP server label, when applicable. */
  mcpServerName?: string;

  /** The tool name on its MCP server, when applicable. */
  mcpToolName?: string;

  /** Whether the execution succeeded, present after completion. */
  success?: boolean;

  /** The successful result as received by the model. */
  result?: SessionCopilotToolExecutionResult;

  /** The failure as received by the model. */
  error?: SessionCopilotToolExecutionError;

  /** The environment-reported exit code for a shell execution. */
  shellExecution?: SessionShellExecutionResult;

  ...Record<unknown>;
}

/** The native successful result, including available detailed or structured content and citations. Internal binaryResultsForLlm and uiResource fields are not returned. */
model SessionCopilotToolExecutionResult {
  /** The full result text. */
  content: string;

  ...Record<unknown>;
}

/** A failed or interrupted tool execution. */
model SessionCopilotToolExecutionError {
  /** The failure text received by the model. */
  message: string;

  /** A failure category, when available. */
  code?: string;

  ...Record<unknown>;
}

/** The shell result reported by the Environment. */
model SessionShellExecutionResult {
  /** The process exit code. A nonzero code does not by itself mean the tool failed. */
  exitCode: int64;
}

/** The purpose of an assistant message. */
union SessionMessagePhase {
  string,

  /** Progress or explanatory text. */
  commentary: "commentary",

  /** A final answer. */
  final_answer: "final_answer",
}

/** Common discriminator for content in older saved messages. */
model SessionItemContentBase {
  /** The content discriminator. */
  type: string;
}

/** Content parts preserved in older saved messages. */
@discriminated(#{ envelope: "none", discriminatorPropertyName: "type" })
union SessionItemContent extends SessionItemContentBase {
  input_text: SessionItemInputText,
  output_text: SessionItemOutputText,
  input_file: SessionItemInputFile,
}

/** A saved input text part. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionItemInputText extends SessionItemContentBase {
  /** The content discriminator. */
  type: "input_text";

  /** The input text. */
  text: string;
}

/** A saved output text part. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionItemOutputText extends SessionItemContentBase {
  /** The content discriminator. */
  type: "output_text";

  /** The output text. */
  text: string;
}

/** A public file attachment in a saved message. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionItemInputFile extends SessionItemContentBase {
  /** The content discriminator. */
  type: "input_file";

  /** The file's workspace path. */
  path: string;

  /** The Foundry file identifier, when referenced. */
  file_id?: string;

  /** The supplied filename, when available. */
  filename?: string;

  /** The file size, when known. */
  bytes?: int64;
}

/** An older message record. New messages use user.message or copilot.assistant.message. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionMessageItem extends SessionItemBase {
  /** The item discriminator. */
  type: "message";

  /** The message author. */
  role: SessionMessageRole;

  /** The assistant message phase, when recorded. */
  phase?: SessionMessagePhase;

  /** The saved message content. */
  content: SessionItemContent[];
}

/** Authors of older saved message items. */
union SessionMessageRole {
  /** A caller-supplied message. */
  user: "user",

  /** A harness-generated message. */
  assistant: "assistant",
}

/** An older reasoning-summary record. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionReasoningItem extends SessionItemBase {
  /** The item discriminator. */
  type: "reasoning";

  /** The saved summary parts. */
  summary: SessionSummaryText[];
}

/** A reasoning-summary text part. */
model SessionSummaryText {
  /** The content discriminator. */
  type: "summary_text";

  /** The summary text. */
  text: string;
}

/** An older caller-run function record. New calls use copilot.tool.execution. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionFunctionCallItem extends SessionItemBase {
  /** The item discriminator. */
  type: "function_call";

  /** The function call identifier. */
  call_id: string;

  /** The configured function name. */
  name: string;

  /** The function arguments as JSON text. */
  arguments: string;
}

/** An older caller-run function result. New results complete their execution item in place. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionFunctionCallOutputItem extends SessionItemBase {
  /** The item discriminator. */
  type: "function_call_output";

  /** The answered function call. */
  call_id: string;

  /** The successful output, omitted on failure. */
  output?: SessionFunctionCallOutput;

  /** The caller's error text, omitted on success. */
  error?: string;
}

/** The successful output of an older caller-run function. */
#suppress "@azure-tools/typespec-client-generator-core/use-union-hierarchy" "Function output accepts text or an array of text parts, not models with a shared discriminator."
union SessionFunctionCallOutput {
  string,
  SessionItemInputText[],
}

/** An older MCP execution record. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionMcpCallItem extends SessionItemBase {
  /** The item discriminator. */
  type: "mcp_call";

  /** The MCP tool name. */
  name: string;

  /** The configured server label. */
  server_label: string;

  /** The arguments as JSON text. */
  arguments: string;

  /** The result, or null before completion or on failure. */
  output: string | null;

  /** The recorded JSON error, or null when no error was reported. */
  error: unknown;

  /** The child whose call this is, when applicable. */
  subagent_id?: string;
}

/** An older command execution record. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionCommandExecutionItem extends SessionItemBase {
  /** The item discriminator. */
  type: "command_execution";

  /** The command that ran. */
  command: string;

  /** The working directory, when recorded. */
  cwd?: string;

  /** The process exit code, when recorded. */
  exit_code?: int64;

  /** The captured output, when recorded. */
  output?: string;

  /** The elapsed duration in milliseconds, when recorded. */
  duration_ms?: int64;

  /** The child whose command this is, when applicable. */
  subagent_id?: string;
}

/** Informational child token usage, already included in root-turn usage. */
model SessionSubagentUsage {
  /** The child's total token count. */
  @minValue(0)
  total_tokens: int64;
}

/** An older foreground delegation record. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionSubagentCallItem extends SessionItemBase {
  /** The item discriminator. */
  type: "subagent_call";

  /** The child executing the call. */
  subagent_id: string;

  /** The harness-defined child agent type. */
  agent_type: string;

  /** The child name. */
  name: string;

  /** The delegated task description. */
  description: string;

  /** The prompt sent to the child. */
  prompt: string;

  /** The child's output, or null before a result is available. */
  output: string | null;

  /** The recorded JSON error, or null when no error was reported. */
  error: unknown;

  /** Child token usage, when reported. */
  usage?: SessionSubagentUsage;
}

/** An older background delegation record. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionCreateSubagentCallItem extends SessionItemBase {
  /** The item discriminator. */
  type: "create_subagent_call";

  /** The requesting agent. */
  agent_id: string;

  /** The created child, or null when refused. */
  subagent_id: string | null;

  /** The child agent type, when known. */
  agent_type: string | null;

  /** The child name, when known. */
  name: string | null;

  /** The prompt as saved content parts. */
  content: SessionItemContent[];

  /** The selected model, when known. */
  `model`: string | null;

  /** The selected effort, when known. */
  reasoning_effort: string | null;

  /** The recorded JSON error, or null when no error was reported. */
  error: unknown;
}

/** An older message sent to one child. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionSendSubagentInputCallItem extends SessionItemBase {
  /** The item discriminator. */
  type: "send_subagent_input_call";

  /** The requesting agent. */
  sender_agent_id: string;

  /** The target child, or null if it could not be resolved. */
  recipient_agent_id: string | null;

  /** The message as saved content parts. */
  content: SessionItemContent[];

  /** The recorded JSON error, or null when no error was reported. */
  error: unknown;
}

/** An older child-status read. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionWaitForSubagentsCallItem extends SessionItemBase {
  /** The item discriminator. */
  type: "wait_for_subagents_call";

  /** The requesting agent. */
  sender_agent_id: string;

  /** The children whose status was requested. */
  recipient_agent_ids: string[];

  /** The recorded JSON error, or null when no error was reported. */
  error: unknown;
}

/** An older child-to-parent message. New child answers are returned in the read_agent execution result. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionAgentMessageItem extends SessionItemBase {
  /** The original item discriminator. */
  type: "agent_message";

  /** The child sending the message. */
  sender_agent_id: string;

  /** The agent receiving the message. */
  recipient_agent_id: string;

  /** The saved answer text. */
  content: SessionItemOutputText[];
}

/** An older Copilot task call. New task calls use copilot.tool.execution. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionTaskCallItem extends SessionItemBase {
  /** The item discriminator. */
  type: "task_call";

  /** The native task arguments as JSON text. */
  arguments: string;

  /** The child started by the call, or null when refused. */
  subagent_id: string | null;

  /** The foreground child's output, when available. */
  output?: string;

  /** The foreground child's token usage, when available. */
  usage?: SessionSubagentUsage;

  /** The recorded JSON error, or null when no error was reported. */
  error: unknown;
}

/** An older Copilot read_agent call. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionReadAgentCallItem extends SessionItemBase {
  /** The item discriminator. */
  type: "read_agent_call";

  /** The native arguments as JSON text. */
  arguments: string;

  /** The result received by the model, when available. */
  output?: string;

  /** The recorded JSON error, or null when no error was reported. */
  error: unknown;
}

/** An older Copilot write_agent call. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionWriteAgentCallItem extends SessionItemBase {
  /** The item discriminator. */
  type: "write_agent_call";

  /** The native arguments as JSON text. */
  arguments: string;

  /** The recorded JSON error, or null when no error was reported. */
  error: unknown;
}

/** An older built-in tool record, retained under its original discriminator. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionBuiltinCallItem<Type extends string> extends SessionItemBase {
  /** The original built-in call discriminator. */
  type: Type;

  /** The model's call identifier. */
  call_id: string;

  /** The native arguments, unchanged. */
  arguments: unknown;

  /** The result received by the model, or null when unavailable. */
  output: string | null;

  /** The recorded JSON error, or null when no error was reported. */
  error: unknown;

  /** The child whose call this is, when applicable. */
  subagent_id?: string;

  /** The process exit code, when recorded. */
  exit_code?: int64;

  /** The shell identifier, when recorded. */
  shell_id?: string;

  /** The elapsed duration in milliseconds, when recorded. */
  duration_ms?: int64;
}

/** An older generic tool invocation accepted by the gateway. New calls use copilot.tool.execution. */
model SessionLegacyToolCallItem is SessionBuiltinCallItem<"tool_call">;

/** An older bash invocation. */
model SessionBashCallItem is SessionBuiltinCallItem<"bash_call">;

/** An older read_bash invocation. */
model SessionReadBashCallItem is SessionBuiltinCallItem<"read_bash_call">;

/** An older stop_bash invocation. */
model SessionStopBashCallItem is SessionBuiltinCallItem<"stop_bash_call">;

/** An older list_bash invocation. */
model SessionListBashCallItem is SessionBuiltinCallItem<"list_bash_call">;

/** An older view invocation. */
model SessionViewCallItem is SessionBuiltinCallItem<"view_call">;

/** An older create invocation. */
model SessionCreateCallItem is SessionBuiltinCallItem<"create_call">;

/** An older edit invocation. */
model SessionEditCallItem is SessionBuiltinCallItem<"edit_call">;

/** An older glob invocation. */
model SessionGlobCallItem is SessionBuiltinCallItem<"glob_call">;

/** An older grep invocation. */
model SessionGrepCallItem is SessionBuiltinCallItem<"grep_call">;

/** An older web_fetch invocation. */
model SessionWebFetchCallItem is SessionBuiltinCallItem<"web_fetch_call">;

/** An older todo_create invocation. */
model SessionTodoCreateCallItem is SessionBuiltinCallItem<"todo_create_call">;

/** An older todo_update invocation. */
model SessionTodoUpdateCallItem is SessionBuiltinCallItem<"todo_update_call">;

/** An older todo_list invocation. */
model SessionTodoListCallItem is SessionBuiltinCallItem<"todo_list_call">;

/** An older todo_get invocation. */
model SessionTodoGetCallItem is SessionBuiltinCallItem<"todo_get_call">;

/** Common fields for current harness output items. */
model SessionOutputItemBase {
  ...SessionItemBase;
}

/** Current Copilot output, excluding user messages and older history-only shapes. */
@discriminated(#{ envelope: "none", discriminatorPropertyName: "type" })
@extension("x-ms-foundry-meta", ManagedAgentsRequiredPreviews)
union SessionOutputItem extends SessionOutputItemBase {
  `copilot.assistant.message`: SessionOutputMessageItem,
  `copilot.assistant.reasoning`: SessionOutputReasoningItem,
  `copilot.tool.execution`: SessionOutputToolExecutionItem,
}

/** A native assistant message returned as output. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionOutputMessageItem extends SessionOutputItemBase {
  ...SessionCopilotAssistantMessageItem;
}

/** A native reasoning summary returned as output. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionOutputReasoningItem extends SessionOutputItemBase {
  ...SessionCopilotAssistantReasoningItem;
}

/** A native tool execution returned as output. */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "union-extends requires inherited variants; @discriminated on the union supplies the discriminator."
model SessionOutputToolExecutionItem extends SessionOutputItemBase {
  ...SessionCopilotToolExecutionItem;
}
