using Azure.ClientGenerator.Core;
using Azure.AI.Projects;

namespace Azure.AI.Projects.Beta.VoiceAgents {
  // Client secrets require the VoiceAgents=V1Preview opt-in, so they live on .beta.voice_agents.
  @@clientLocation(
    VoiceAgentClientSecrets.createVoiceClientSecret,
    Azure.AI.Projects.Beta.VoiceAgents
  );

  interface Telephony {}
  @@clientLocation(TelephonyCampaigns.getOperation, Telephony);
  @@clientLocation(TelephonyCampaigns.create, Telephony);
  @@clientLocation(TelephonyCampaigns.get, Telephony);
  @@clientLocation(TelephonyCampaigns.list, Telephony);
  @@clientLocation(TelephonyCampaigns.cancel, Telephony);
  @@clientLocation(TelephonyCampaigns.delete, Telephony);
  @@clientLocation(TelephonyCampaigns.listValidationErrors, Telephony);
}

/** Operations for managing voice-agent telephony calls and stored Realtime conversations. */
namespace Azure.AI.Projects.VoiceAgents {
  /** Operations for reading and deleting stored Realtime conversations and their audio. */
  interface Conversations {}
  @@clientLocation(
    AgentEndpointConversations.listAgentConversations,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.getAgentConversation,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.deleteAgentConversation,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.listAgentConversationResponses,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.getAgentConversationResponse,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.listAgentConversationResponseItems,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.listAgentConversationItems,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.getAgentConversationItem,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.getAgentConversationAudioItem,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.getAgentConversationAudioItemContent,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.getAgentConversationGeneratedAudioItem,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.getAgentConversationGeneratedAudioItemContent,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.getAgentConversationAudio,
    Conversations
  );
  @@clientLocation(
    AgentEndpointConversations.getAgentConversationAudioContent,
    Conversations
  );
}

namespace Azure.AI.Projects.Beta.VoiceAgents {
  interface LiveConversations {}
  @@clientLocation(
    AgentEndpointLiveConversations.listLiveAgentConversations,
    LiveConversations
  );
  @@clientLocation(
    AgentEndpointLiveConversations.getLiveAgentConversation,
    LiveConversations
  );
  @@clientLocation(
    AgentEndpointLiveConversations.deleteLiveAgentConversation,
    LiveConversations
  );
  @@clientLocation(
    AgentEndpointLiveConversations.listLiveAgentConversationItems,
    LiveConversations
  );
  @@clientLocation(
    AgentEndpointLiveConversations.getLiveAgentConversationItem,
    LiveConversations
  );
  @@clientLocation(
    AgentEndpointLiveConversations.getLiveAgentConversationAudioItem,
    LiveConversations
  );
  @@clientLocation(
    AgentEndpointLiveConversations.getLiveAgentConversationAudioItemContent,
    LiveConversations
  );
  @@clientLocation(
    AgentEndpointLiveConversations.getLiveAgentConversationAudio,
    LiveConversations
  );
  @@clientLocation(
    AgentEndpointLiveConversations.getLiveAgentConversationAudioContent,
    LiveConversations
  );
}

namespace Azure.AI.Projects.VoiceAgents {
  /** Operations for managing voice-agent telephony bindings, calls, and call jobs. */
  interface Telephony {}
  @@clientLocation(AgentTelephony.createTelephonyBinding, Telephony);
  @@clientLocation(AgentTelephony.listTelephonyBindings, Telephony);
  @@clientLocation(AgentTelephony.getTelephonyBinding, Telephony);
  @@clientLocation(AgentTelephony.updateTelephonyBinding, Telephony);
  @@clientLocation(AgentTelephony.deleteTelephonyBinding, Telephony);
  @@clientLocation(AgentTelephony.listTelephonyCalls, Telephony);
  @@clientLocation(AgentTelephony.getTelephonyCall, Telephony);
  @@clientLocation(AgentTelephony.transferTelephonyCall, Telephony);
  @@clientLocation(AgentTelephony.endTelephonyCall, Telephony);
  @@clientLocation(AgentTelephony.getTelephonyTransferTargets, Telephony);
  @@clientLocation(AgentTelephony.replaceTelephonyTransferTargets, Telephony);
  @@clientLocation(AgentTelephony.createTelephonyCallJob, Telephony);
  @@clientLocation(AgentTelephony.getTelephonyCallJob, Telephony);
  @@clientLocation(AgentTelephony.listTelephonyCallJobs, Telephony);
  @@clientLocation(AgentTelephony.deleteTelephonyCallJob, Telephony);
  @@clientLocation(AgentTelephony.cancelTelephonyCallJob, Telephony);
}
