param(    
    [Parameter(Mandatory = $true)]
    $ReleasePlanWorkItemId,
    [Parameter(Mandatory = $true)]
    $PullRequestUrl,
    [Parameter(Mandatory = $true)]
    [AllowEmptyString()]
    $Status,
    [Parameter(Mandatory = $true)]
    $SdkRepoName
)

<#
.SYNOPSIS
Updates the pull request URL and status in the specified release plan work item for a given programming language.

.PARAMETER ReleasePlanWorkItemId
The ID of the release plan work item to update.

.PARAMETER PullRequestUrl
The URL of the pull request to set in the release plan.

.PARAMETER Status
The status of the pull request. When empty (SDK PR update was skipped), only the generation status is set to Completed
and the existing pull request URL and status are left unchanged.

.PARAMETER SdkRepoName
The name of the repository associated with the pull request.

#>

Set-StrictMode -Version 3
. $PSScriptRoot/../common/scripts/Helpers/DevOps-WorkItem-Helpers.ps1

$languageName = $SdkRepoName.replace('azure-sdk-for-', '')

function Test-IsProvisioningEmitter() {
    # Prefer the shared helper from eng/common once it is synced from azure-sdk-tools.
    if (Get-Command Test-IsProvisioningTypeSpecEmitter -ErrorAction SilentlyContinue) {
        return Test-IsProvisioningTypeSpecEmitter
    }

    # Azure DevOps exposes the TypeSpecEmitter pipeline variable as TYPESPECEMITTER, and Linux env names are case-sensitive.
    $emitterEntry = [Environment]::GetEnvironmentVariables().GetEnumerator() |
        Where-Object { $_.Key -ieq "TypeSpecEmitter" } |
        Select-Object -First 1
    if (!$emitterEntry) {
        return $false
    }

    $provisioningEmitters = @(
        "@azure-typespec/http-client-csharp-provisioning",
        "@azure-tools/typespec-ts-provisioning"
    )
    return $provisioningEmitters -contains "$($emitterEntry.Value)".Trim()
}

if ([string]::IsNullOrWhiteSpace($Status)) {
    $devopsFieldLanguage = Get-LanguageDevOpsName -LanguageShort $languageName
    if (!$devopsFieldLanguage) {
        Write-Host "Unsupported language to update release plan, language [$languageName]"
        return
    }
    if (Test-IsProvisioningEmitter) {
        Write-Host "Provisioning SDK emitter detected. Updating provisioning generation status for language [$languageName]."
        $devopsFieldLanguage = "$($devopsFieldLanguage)Provisioning"
    }
    Write-Host "SDK pull request was not updated. Setting only the generation status in release plan [$ReleasePlanWorkItemId] for language [$languageName]"
    UpdateWorkItem -id $ReleasePlanWorkItemId -fields @("`"GenerationStatusFor$($devopsFieldLanguage)=Completed`"") | Out-Null
    Write-Host "Updated generation status in release plan"
    return
}

Write-Host "Updating pull request [$PullRequestUrl] in release plan [$ReleasePlanWorkItemId] for language [$languageName]"
Update-PullRequestInReleasePlan $ReleasePlanWorkItemId $PullRequestUrl $Status $languageName
Write-Host "Updated pull request in release plan"