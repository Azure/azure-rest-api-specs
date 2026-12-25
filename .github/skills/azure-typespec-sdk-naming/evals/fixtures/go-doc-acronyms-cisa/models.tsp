namespace Microsoft.IoTFirmwareDefense;

@doc("KEV (Known Exploited Vulnerabilities) data related to a CVE, published by CISA.")
model KevProperties {
  @doc("The date the vulnerability was added to the KEV catalog.")
  dateAdded: plainDate;
}

model CveSummaryResource {
  @doc("Total number of CVEs found in the CISA KEV (Known Exploited Vulnerabilities) catalog.")
  cisaKevCount?: int64;
}

model LatestCveSummaryResource {
  @doc("Total number of CVEs found in the CISA KEV (Known Exploited Vulnerabilities) catalog.")
  cisaKevCount?: int64;

  @doc("The change in the number of CVEs found in the CISA KEV (Known Exploited Vulnerabilities) catalog since the prior CVE analysis.")
  diffCisaKevCount?: int64;
}
