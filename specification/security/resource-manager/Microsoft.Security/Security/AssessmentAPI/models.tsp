import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "../Common/main.tsp";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using Common;

namespace AssessmentAPI;

/**
 * Tactic of the assessment
 */
union Tactics {
  string,

  /**
   * Reconnaissance
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Reconnaissance: "Reconnaissance",

  /**
   * Resource Development
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Resource Development`: "Resource Development",

  /**
   * Initial Access
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Initial Access`: "Initial Access",

  /**
   * Execution
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Execution: "Execution",

  /**
   * Persistence
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Persistence: "Persistence",

  /**
   * Privilege Escalation
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Privilege Escalation`: "Privilege Escalation",

  /**
   * Defense Evasion
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Defense Evasion`: "Defense Evasion",

  /**
   * Credential Access
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Credential Access`: "Credential Access",

  /**
   * Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Discovery: "Discovery",

  /**
   * Lateral Movement
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Lateral Movement`: "Lateral Movement",

  /**
   * Collection
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Collection: "Collection",

  /**
   * Command and Control
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Command and Control`: "Command and Control",

  /**
   * Exfiltration
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Exfiltration: "Exfiltration",

  /**
   * Impact
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Impact: "Impact",
}

/**
 * Techniques of the assessment
 */
union Techniques {
  string,

  /**
   * Abuse Elevation Control Mechanism
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Abuse Elevation Control Mechanism`: "Abuse Elevation Control Mechanism",

  /**
   * Access Token Manipulation
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Access Token Manipulation`: "Access Token Manipulation",

  /**
   * Account Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Account Discovery`: "Account Discovery",

  /**
   * Account Manipulation
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Account Manipulation`: "Account Manipulation",

  /**
   * Active Scanning
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Active Scanning`: "Active Scanning",

  /**
   * Application Layer Protocol
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Application Layer Protocol`: "Application Layer Protocol",

  /**
   * Audio Capture
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Audio Capture`: "Audio Capture",

  /**
   * Boot or Logon Autostart Execution
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Boot or Logon Autostart Execution`: "Boot or Logon Autostart Execution",

  /**
   * Boot or Logon Initialization Scripts
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Boot or Logon Initialization Scripts`: "Boot or Logon Initialization Scripts",

  /**
   * Brute Force
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Brute Force`: "Brute Force",

  /**
   * Cloud Infrastructure Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Cloud Infrastructure Discovery`: "Cloud Infrastructure Discovery",

  /**
   * Cloud Service Dashboard
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Cloud Service Dashboard`: "Cloud Service Dashboard",

  /**
   * Cloud Service Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Cloud Service Discovery`: "Cloud Service Discovery",

  /**
   * Command and Scripting Interpreter
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Command and Scripting Interpreter`: "Command and Scripting Interpreter",

  /**
   * Compromise Client Software Binary
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Compromise Client Software Binary`: "Compromise Client Software Binary",

  /**
   * Compromise Infrastructure
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Compromise Infrastructure`: "Compromise Infrastructure",

  /**
   * Container and Resource Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Container and Resource Discovery`: "Container and Resource Discovery",

  /**
   * Create Account
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Create Account`: "Create Account",

  /**
   * Create or Modify System Process
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Create or Modify System Process`: "Create or Modify System Process",

  /**
   * Credentials from Password Stores
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Credentials from Password Stores`: "Credentials from Password Stores",

  /**
   * Data Destruction
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Data Destruction`: "Data Destruction",

  /**
   * Data Encrypted for Impact
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Data Encrypted for Impact`: "Data Encrypted for Impact",

  /**
   * Data from Cloud Storage Object
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Data from Cloud Storage Object`: "Data from Cloud Storage Object",

  /**
   * Data from Configuration Repository
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Data from Configuration Repository`: "Data from Configuration Repository",

  /**
   * Data from Information Repositories
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Data from Information Repositories`: "Data from Information Repositories",

  /**
   * Data from Local System
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Data from Local System`: "Data from Local System",

  /**
   * Data Manipulation
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Data Manipulation`: "Data Manipulation",

  /**
   * Data Staged
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Data Staged`: "Data Staged",

  /**
   * Defacement
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Defacement: "Defacement",

  /**
   * Deobfuscate/Decode Files or Information
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Deobfuscate/Decode Files or Information`: "Deobfuscate/Decode Files or Information",

  /**
   * Disk Wipe
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Disk Wipe`: "Disk Wipe",

  /**
   * Domain Trust Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Domain Trust Discovery`: "Domain Trust Discovery",

  /**
   * Drive-by Compromise
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Drive-by Compromise`: "Drive-by Compromise",

  /**
   * Dynamic Resolution
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Dynamic Resolution`: "Dynamic Resolution",

  /**
   * Endpoint Denial of Service
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Endpoint Denial of Service`: "Endpoint Denial of Service",

  /**
   * Event Triggered Execution
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Event Triggered Execution`: "Event Triggered Execution",

  /**
   * Exfiltration Over Alternative Protocol
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Exfiltration Over Alternative Protocol`: "Exfiltration Over Alternative Protocol",

  /**
   * Exploit Public-Facing Application
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Exploit Public-Facing Application`: "Exploit Public-Facing Application",

  /**
   * Exploitation for Client Execution
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Exploitation for Client Execution`: "Exploitation for Client Execution",

  /**
   * Exploitation for Credential Access
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Exploitation for Credential Access`: "Exploitation for Credential Access",

  /**
   * Exploitation for Defense Evasion
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Exploitation for Defense Evasion`: "Exploitation for Defense Evasion",

  /**
   * Exploitation for Privilege Escalation
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Exploitation for Privilege Escalation`: "Exploitation for Privilege Escalation",

  /**
   * Exploitation of Remote Services
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Exploitation of Remote Services`: "Exploitation of Remote Services",

  /**
   * External Remote Services
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `External Remote Services`: "External Remote Services",

  /**
   * Fallback Channels
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Fallback Channels`: "Fallback Channels",

  /**
   * File and Directory Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `File and Directory Discovery`: "File and Directory Discovery",

  /**
   * Gather Victim Network Information
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Gather Victim Network Information`: "Gather Victim Network Information",

  /**
   * Hide Artifacts
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Hide Artifacts`: "Hide Artifacts",

  /**
   * Hijack Execution Flow
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Hijack Execution Flow`: "Hijack Execution Flow",

  /**
   * Impair Defenses
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Impair Defenses`: "Impair Defenses",

  /**
   * Implant Container Image
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Implant Container Image`: "Implant Container Image",

  /**
   * Indicator Removal on Host
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Indicator Removal on Host`: "Indicator Removal on Host",

  /**
   * Indirect Command Execution
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Indirect Command Execution`: "Indirect Command Execution",

  /**
   * Ingress Tool Transfer
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Ingress Tool Transfer`: "Ingress Tool Transfer",

  /**
   * Input Capture
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Input Capture`: "Input Capture",

  /**
   * Inter-Process Communication
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Inter-Process Communication`: "Inter-Process Communication",

  /**
   * Lateral Tool Transfer
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Lateral Tool Transfer`: "Lateral Tool Transfer",

  /**
   * Man-in-the-Middle
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Man-in-the-Middle`: "Man-in-the-Middle",

  /**
   * Masquerading
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Masquerading: "Masquerading",

  /**
   * Modify Authentication Process
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Modify Authentication Process`: "Modify Authentication Process",

  /**
   * Modify Registry
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Modify Registry`: "Modify Registry",

  /**
   * Network Denial of Service
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Network Denial of Service`: "Network Denial of Service",

  /**
   * Network Service Scanning
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Network Service Scanning`: "Network Service Scanning",

  /**
   * Network Sniffing
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Network Sniffing`: "Network Sniffing",

  /**
   * Non-Application Layer Protocol
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Non-Application Layer Protocol`: "Non-Application Layer Protocol",

  /**
   * Non-Standard Port
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Non-Standard Port`: "Non-Standard Port",

  /**
   * Obtain Capabilities
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Obtain Capabilities`: "Obtain Capabilities",

  /**
   * Obfuscated Files or Information
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Obfuscated Files or Information`: "Obfuscated Files or Information",

  /**
   * Office Application Startup
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Office Application Startup`: "Office Application Startup",

  /**
   * OS Credential Dumping
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `OS Credential Dumping`: "OS Credential Dumping",

  /**
   * Permission Groups Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Permission Groups Discovery`: "Permission Groups Discovery",

  /**
   * Phishing
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Phishing: "Phishing",

  /**
   * Pre-OS Boot
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Pre-OS Boot`: "Pre-OS Boot",

  /**
   * Process Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Process Discovery`: "Process Discovery",

  /**
   * Process Injection
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Process Injection`: "Process Injection",

  /**
   * Protocol Tunneling
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Protocol Tunneling`: "Protocol Tunneling",

  /**
   * Proxy
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Proxy: "Proxy",

  /**
   * Query Registry
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Query Registry`: "Query Registry",

  /**
   * Remote Access Software
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Remote Access Software`: "Remote Access Software",

  /**
   * Remote Service Session Hijacking
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Remote Service Session Hijacking`: "Remote Service Session Hijacking",

  /**
   * Remote Services
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Remote Services`: "Remote Services",

  /**
   * Remote System Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Remote System Discovery`: "Remote System Discovery",

  /**
   * Resource Hijacking
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Resource Hijacking`: "Resource Hijacking",

  /**
   * Scheduled Task/Job
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Scheduled Task/Job`: "Scheduled Task/Job",

  /**
   * Screen Capture
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Screen Capture`: "Screen Capture",

  /**
   * Search Victim-Owned Websites
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Search Victim-Owned Websites`: "Search Victim-Owned Websites",

  /**
   * Server Software Component
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Server Software Component`: "Server Software Component",

  /**
   * Service Stop
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Service Stop`: "Service Stop",

  /**
   * Signed Binary Proxy Execution
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Signed Binary Proxy Execution`: "Signed Binary Proxy Execution",

  /**
   * Software Deployment Tools
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Software Deployment Tools`: "Software Deployment Tools",

  /**
   * SQL Stored Procedures
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `SQL Stored Procedures`: "SQL Stored Procedures",

  /**
   * Steal or Forge Kerberos Tickets
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Steal or Forge Kerberos Tickets`: "Steal or Forge Kerberos Tickets",

  /**
   * Subvert Trust Controls
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Subvert Trust Controls`: "Subvert Trust Controls",

  /**
   * Supply Chain Compromise
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Supply Chain Compromise`: "Supply Chain Compromise",

  /**
   * System Information Discovery
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `System Information Discovery`: "System Information Discovery",

  /**
   * Taint Shared Content
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Taint Shared Content`: "Taint Shared Content",

  /**
   * Traffic Signaling
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Traffic Signaling`: "Traffic Signaling",

  /**
   * Transfer Data to Cloud Account
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Transfer Data to Cloud Account`: "Transfer Data to Cloud Account",

  /**
   * Trusted Relationship
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Trusted Relationship`: "Trusted Relationship",

  /**
   * Unsecured Credentials
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Unsecured Credentials`: "Unsecured Credentials",

  /**
   * User Execution
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `User Execution`: "User Execution",

  /**
   * Valid Accounts
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Valid Accounts`: "Valid Accounts",

  /**
   * Windows Management Instrumentation
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `Windows Management Instrumentation`: "Windows Management Instrumentation",

  /**
   * File and Directory Permissions Modification
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  `File and Directory Permissions Modification`: "File and Directory Permissions Modification",
}

/**
 * The categories of resource that is at risk when the assessment is unhealthy
 */
union Categories {
  string,

  /**
   * Compute
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Compute: "Compute",

  /**
   * Networking
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Networking: "Networking",

  /**
   * Data
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Data: "Data",

  /**
   * IdentityAndAccess
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  IdentityAndAccess: "IdentityAndAccess",

  /**
   * IoT
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  IoT: "IoT",

  /**
   * Container
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Container: "Container",

  /**
   * AppServices
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  AppServices: "AppServices",
}

/**
 * The user impact of the assessment
 */
union UserImpact {
  string,

  /**
   * Low
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Low: "Low",

  /**
   * Moderate
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Moderate: "Moderate",

  /**
   * High
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  High: "High",
}

/**
 * The implementation effort required to remediate this assessment
 */
union ImplementationEffort {
  string,

  /**
   * Low
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Low: "Low",

  /**
   * Moderate
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Moderate: "Moderate",

  /**
   * High
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  High: "High",
}

/**
 * Threats impact of the assessment
 */
union Threats {
  string,

  /**
   * accountBreach
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  accountBreach: "accountBreach",

  /**
   * dataExfiltration
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  dataExfiltration: "dataExfiltration",

  /**
   * dataSpillage
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  dataSpillage: "dataSpillage",

  /**
   * maliciousInsider
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  maliciousInsider: "maliciousInsider",

  /**
   * elevationOfPrivilege
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  elevationOfPrivilege: "elevationOfPrivilege",

  /**
   * threatResistance
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  threatResistance: "threatResistance",

  /**
   * missingCoverage
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  missingCoverage: "missingCoverage",

  /**
   * denialOfService
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  denialOfService: "denialOfService",
}

/**
 * BuiltIn if the assessment based on built-in Azure Policy definition, Custom if the assessment based on custom Azure Policy definition
 */
union AssessmentType {
  string,

  /**
   * Unknown assessment type
   */
  Unknown: "Unknown",

  /**
   * Microsoft Defender for Cloud managed assessments
   */
  BuiltIn: "BuiltIn",

  /**
   * User defined custom assessments
   */
  Custom: "Custom",

  /**
   * User defined policies that are automatically ingested from Azure Policy to Microsoft Defender for Cloud
   */
  CustomPolicy: "CustomPolicy",

  /**
   * User assessments pushed directly by the user or other third party to Microsoft Defender for Cloud
   */
  CustomerManaged: "CustomerManaged",

  /**
   * Microsoft Defender for Cloud managed policies
   */
  BuiltInPolicy: "BuiltInPolicy",

  /**
   * Third party assessments that are verified by Microsoft Defender for Cloud
   */
  VerifiedPartner: "VerifiedPartner",

  /**
   * Microsoft Defender for Cloud managed policies that are manually created by the user
   */
  ManualBuiltInPolicy: "ManualBuiltInPolicy",

  /**
   * Microsoft Defender for Cloud managed assessments that are manually created by the user
   */
  ManualBuiltIn: "ManualBuiltIn",

  /**
   * User defined policies that are manually created by the user
   */
  ManualCustomPolicy: "ManualCustomPolicy",

  /**
   * Microsoft Defender for Cloud managed assessments that are dynamically created by the system
   */
  DynamicBuiltIn: "DynamicBuiltIn",
}

/**
 * Programmatic code for the status of the assessment
 */
union AssessmentStatusCode {
  string,

  /**
   * The resource is healthy
   */
  Healthy: "Healthy",

  /**
   * The resource has a security issue that needs to be addressed
   */
  Unhealthy: "Unhealthy",

  /**
   * Assessment for this resource did not happen
   */
  NotApplicable: "NotApplicable",
}

/**
 * The risk level
 */
union RiskLevel {
  string,

  /**
   * None
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  None: "None",

  /**
   * Low
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Low: "Low",

  /**
   * Medium
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Medium: "Medium",

  /**
   * High
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  High: "High",

  /**
   * Critical
   */
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  Critical: "Critical",
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
union ExpandEnum {
  string,

  /**
   * All links associated with an assessment
   */
  links: "links",

  /**
   * Assessment metadata
   */
  metadata: "metadata",
}

/**
 * List of security assessment metadata
 */
model SecurityAssessmentMetadataResponseList {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @pageItems
  @visibility(Lifecycle.Read)
  value?: SecurityAssessmentMetadataResponse[];

  /**
   * The URI to fetch the next page.
   */
  @nextLink
  // FIXME: (url) Please double check that this is the correct type for your scenario.
  nextLink?: url;
}

/**
 * Describes properties of an assessment metadata response.
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SecurityAssessmentMetadataPropertiesResponse
  extends SecurityAssessmentMetadataProperties {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  publishDates?: SecurityAssessmentMetadataPropertiesResponsePublishDates;

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @pattern("^[0-9]{2}/[0-9]{4}$")
  plannedDeprecationDate?: string;

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  tactics?: Tactics[];
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  techniques?: Techniques[];
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/casing-style" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SecurityAssessmentMetadataPropertiesResponsePublishDates {
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @pattern("^([0-9]{2}/){2}[0-9]{4}$")
  GA?: string;

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  @pattern("^([0-9]{2}/){2}[0-9]{4}$")
  public: string;
}

/**
 * Describes properties of an assessment metadata.
 */
model SecurityAssessmentMetadataProperties {
  /**
   * User friendly display name of the assessment
   */
  displayName: string;

  /**
   * Azure resource ID of the policy definition that turns this assessment calculation on
   */
  @visibility(Lifecycle.Read)
  policyDefinitionId?: string;

  /**
   * Human readable description of the assessment
   */
  description?: string;

  /**
   * Human readable description of what you should do to mitigate this security issue
   */
  remediationDescription?: string;

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  categories?: Categories[];

  /**
   * The severity level of the assessment
   */
  severity: Severity;

  /**
   * The user impact of the assessment
   */
  userImpact?: UserImpact;

  /**
   * The implementation effort required to remediate this assessment
   */
  implementationEffort?: ImplementationEffort;

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  threats?: Threats[];

  /**
   * True if this assessment is in preview release status
   */
  preview?: boolean;

  /**
   * BuiltIn if the assessment based on built-in Azure Policy definition, Custom if the assessment based on custom Azure Policy definition
   */
  assessmentType: AssessmentType;

  /**
   * Describes the partner that created the assessment
   */
  partnerData?: SecurityAssessmentMetadataPartnerData;
}

/**
 * Describes the partner that created the assessment
 */
model SecurityAssessmentMetadataPartnerData {
  /**
   * Name of the company of the partner
   */
  partnerName: string;

  /**
   * Name of the product of the partner that created the assessment
   */
  productName?: string;

  /**
   * Secret to authenticate the partner and verify it created the assessment - write only
   */
  @secret
  secret: string;
}

/**
 * Page of a security assessments list
 */
model SecurityAssessmentList {
  /**
   * Collection of security assessments in this page
   */
  @pageItems
  @visibility(Lifecycle.Read)
  value?: SecurityAssessmentResponse[];

  /**
   * The URI to fetch the next page.
   */
  @nextLink
  // FIXME: (url) Please double check that this is the correct type for your scenario.
  nextLink?: url;
}

/**
 * Describes properties of an assessment.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SecurityAssessmentPropertiesResponse
  extends SecurityAssessmentPropertiesBase {
  /**
   * The result of the assessment
   */
  status: AssessmentStatusResponse;
}

/**
 * The result of the assessment
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model AssessmentStatusResponse extends AssessmentStatus {
  /**
   * The time that the assessment was created and first evaluated. Returned as UTC time in ISO 8601 format
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  firstEvaluationDate?: utcDateTime;

  /**
   * The time that the status of the assessment last changed. Returned as UTC time in ISO 8601 format
   */
  @visibility(Lifecycle.Read)
  // FIXME: (utcDateTime) Please double check that this is the correct type for your scenario.
  statusChangeDate?: utcDateTime;
}

/**
 * The result of the assessment
 */
model AssessmentStatus {
  /**
   * Programmatic code for the status of the assessment
   */
  code: AssessmentStatusCode;

  /**
   * Programmatic code for the cause of the assessment status
   */
  cause?: string;

  /**
   * Human readable description of the assessment status
   */
  description?: string;
}

/**
 * Describes properties of an assessment.
 */
model SecurityAssessmentPropertiesBase {
  /**
   * External model of risk result
   */
  risk?: SecurityAssessmentPropertiesBaseRisk;

  /**
   * Details of the resource that was assessed
   */
  resourceDetails: ResourceDetails;

  /**
   * User friendly display name of the assessment
   */
  @visibility(Lifecycle.Read)
  displayName?: string;

  /**
   * Additional data regarding the assessment
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  additionalData?: Record<string>;

  /**
   * Links relevant to the assessment
   */
  @visibility(Lifecycle.Read)
  links?: AssessmentLinks;

  /**
   * Describes properties of an assessment metadata.
   */
  metadata?: SecurityAssessmentMetadataProperties;

  /**
   * Data regarding 3rd party partner integration
   */
  partnersData?: SecurityAssessmentPartnerData;
}

/**
 * External model of risk result
 */
model SecurityAssessmentPropertiesBaseRisk {
  /**
   * The factors of the risk adding base factor
   */
  riskFactors?: string[];

  /**
   * The risk level
   */
  level?: RiskLevel;

  /**
   * The attack paths references of the risk
   */
  attackPathsReferences?: string[];

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  paths?: SecurityAssessmentPropertiesBaseRiskPathsItem[];

  /**
   * Indicates if the risk is contextual or static
   */
  isContextualRisk?: boolean;
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SecurityAssessmentPropertiesBaseRiskPathsItem {
  /**
   * Unique identifier for the path
   */
  id?: string;

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  nodes?: SecurityAssessmentPropertiesBaseRiskPathsItemNodesItem[];

  /**
   * Connections between nodes
   */
  edges?: SecurityAssessmentPropertiesBaseRiskPathsItemEdgeItem[];
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SecurityAssessmentPropertiesBaseRiskPathsItemNodesItem {
  /**
   * Node identifier
   */
  id?: string;

  /**
   * Properties associated with the node
   */
  nodePropertiesLabel?: string[];
}

#suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SecurityAssessmentPropertiesBaseRiskPathsItemEdgeItem {
  /**
   * Edge identifier
   */
  id: string;

  /**
   * Target node identifier
   */
  targetId: string;

  /**
   * Source node identifier
   */
  sourceId: string;
}

/**
 * Links relevant to the assessment
 */
model AssessmentLinks {
  /**
   * Link to assessment in Azure Portal
   */
  @visibility(Lifecycle.Read)
  azurePortalUri?: string;
}

/**
 * Data regarding 3rd party partner integration
 */
model SecurityAssessmentPartnerData {
  /**
   * Name of the company of the partner
   */
  partnerName: string;

  /**
   * secret to authenticate the partner - write only
   */
  @secret
  secret: string;
}

/**
 * Security assessment on a resource
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SecurityAssessment extends Azure.ResourceManager.Foundations.Resource {
  /**
   * Describes properties of an assessment.
   */
  properties?: SecurityAssessmentProperties;
}

/**
 * Describes properties of an assessment.
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SecurityAssessmentProperties extends SecurityAssessmentPropertiesBase {
  /**
   * The result of the assessment
   */
  status: AssessmentStatus;
}

/**
 * Represents a path that composes the risk
 */
model Path {
  /**
   * Path ID
   */
  id: string;

  /**
   * Path Nodes
   */
  nodes: NodeIdentifier[];

  /**
   * Path Edges
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/missing-x-ms-identifiers" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  edges: EdgeIdentifiers[];
}

/**
 * Represents a node in the path
 */
model NodeIdentifier {
  /**
   * The unique identifier of the node
   */
  id: string;

  /**
   * The type of the node
   */
  type: string;
}

/**
 * Represents an edge in the path
 */
model EdgeIdentifiers {
  /**
   * The source node of the edge
   */
  source: string;

  /**
   * The target node of the edge
   */
  target: string;

  /**
   * The type of the edge
   */
  type: string;
}

/**
 * Security assessment metadata
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model SecurityAssessmentMetadata
  extends Azure.ResourceManager.Foundations.Resource {
  /**
   * Describes properties of an assessment metadata.
   */
  properties?: SecurityAssessmentMetadataProperties;
}

/**
 * Details of the Azure resource that was assessed
 */
model AzureResourceDetails extends ResourceDetails {
  /**
   * Azure resource Id of the assessed resource
   */
  @visibility(Lifecycle.Read)
  id?: string;

  /**
   * The platform where the assessed resource resides
   */
  source: "Azure";
}

/**
 * Details of the On Premise resource that was assessed
 */
#suppress "@azure-tools/typespec-azure-core/no-multiple-discriminator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-string-discriminator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model OnPremiseResourceDetails extends ResourceDetails {
  ...OnPremiseResourceDetailsProperties;
  source: Source.OnPremiseResourceDetails;
}

alias OnPremiseResourceDetailsProperties = {
  /**
   * Azure resource Id of the workspace the machine is attached to
   */
  workspaceId: string;

  /**
   * The unique Id of the machine
   */
  vmuuid: string;

  /**
   * The oms agent Id installed on the machine
   */
  sourceComputerId: string;

  /**
   * The name of the machine
   */
  machineName: string;
};

/**
 * Details of the On Premise Sql resource that was assessed
 */
#suppress "@azure-tools/typespec-azure-core/no-multiple-discriminator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@Azure.ClientGenerator.Core.Legacy.hierarchyBuilding(OnPremiseResourceDetails)
model OnPremiseSqlResourceDetails extends ResourceDetails {
  ...OnPremiseResourceDetailsProperties;

  /**
   * The Sql server name installed on the machine
   */
  serverName: string;

  /**
   * The Sql database name installed on the machine
   */
  databaseName: string;

  /**
   * The platform where the assessed resource resides
   */
  source: Source.OnPremiseSql;
}
