<#
.SYNOPSIS
  Enable Microsoft Teams External Access (federation) + core support features:
  cross-tenant chat, calls, meetings, screen sharing, and remote control.

.DESCRIPTION
  - Turns on federation (default: Allow all known M365 domains).
  - Ensures private calling is allowed.
  - Enables meeting features needed for support sessions:
      * Video allowed
      * Screen sharing (entire screen)
      * Give/Request control (including external participants)
  - Leaves file collaboration out on purpose.

.PARAMETER AllowAllKnown
  Use "Allow all known domains" for federation (default). If disabled, you must pass -Domains.

.PARAMETER Domains
  When not using AllowAllKnown, set an explicit allow list (replaces existing list).

.PARAMETER UseDeviceCode
  Device code auth for headless/remote shells. Otherwise interactive login.

.PARAMETER TenantId
  Optional tenant hint for auth.

.PARAMETER OutputJson
  Optional path to write a JSON summary of resulting settings.

#>

[CmdletBinding(SupportsShouldProcess)]
param(
  [switch]$AllowAllKnown = $true,
  [string[]]$Domains = @(),

  [switch]$UseDeviceCode,
  [string]$TenantId,

  [string]$OutputJson
)

function Ensure-TeamsModule {
  if (-not (Get-Module MicrosoftTeams -ListAvailable)) {
    Install-Module MicrosoftTeams -Scope CurrentUser -Force -ErrorAction Stop
  }
  Import-Module MicrosoftTeams -ErrorAction Stop
}

function Connect-Teams {
  if ($UseDeviceCode) {
    if ($TenantId) { Connect-MicrosoftTeams -TenantId $TenantId -UseDeviceAuthentication -ErrorAction Stop | Out-Null }
    else { Connect-MicrosoftTeams -UseDeviceAuthentication -ErrorAction Stop | Out-Null }
  } else {
    if ($TenantId) { Connect-MicrosoftTeams -TenantId $TenantId -ErrorAction Stop | Out-Null }
    else { Connect-MicrosoftTeams -ErrorAction Stop | Out-Null }
  }
}

function Normalize-DomainList([string[]]$list) {
  $o = New-Object 'System.Collections.Generic.List[string]'
  foreach ($d in $list) {
    $s = ($d -as [string]).Trim().ToLower()
    if ([string]::IsNullOrWhiteSpace($s)) { continue }
    if ($s -notmatch '^[a-z0-9]([a-z0-9-]*\.)+[a-z]{2,}$') { throw "Invalid domain: '$d'" }
    if (-not $o.Contains($s)) { $o.Add($s) }
  }
  return $o
}

function Get-FedConfig { Get-CsTenantFederationConfiguration -ErrorAction Stop }

try {
  Ensure-TeamsModule
  try { $null = Get-CsTenant | Out-Null } catch { Connect-Teams }

  if ($PSCmdlet.ShouldProcess("Teams Federation + Support Features")) {
    # 1) External Access (federation)
    Set-CsTenantFederationConfiguration -AllowFederatedUsers $true -AllowTeamsConsumer $false -AllowTeamsConsumerInbound $false -ErrorAction Stop

    if ($AllowAllKnown) {
      $all = New-CsEdgeAllowAllKnownDomains
      Set-CsTenantFederationConfiguration -AllowedDomains $all -ErrorAction Stop
    } else {
      $norm = Normalize-DomainList -list $Domains
      if ($norm.Count -eq 0) { throw "No domains provided and -AllowAllKnown disabled. Provide at least one domain." }
      Set-CsTenantFederationConfiguration -AllowedDomainsAsAList $norm -ErrorAction Stop
    }

    # 2) Calls (1:1) — allow private calling
    Set-CsTeamsCallingPolicy -Identity Global -AllowPrivateCalling $true -ErrorAction Stop

    # 3) Meetings — enable video, screen share, and remote control
    #    ScreenSharingMode options commonly: Disabled | EntireScreen | SingleApplication
    Set-CsTeamsMeetingPolicy -Identity Global `
      -AllowIPVideo $true `
      -ScreenSharingMode EntireScreen `
      -AllowParticipantGiveRequestControl $true `
      -AllowExternalParticipantGiveRequestControl $true `
      -ErrorAction Stop
  }

  # Read back for a simple report
  $fed   = Get-FedConfig
  $call  = Get-CsTeamsCallingPolicy  -Identity Global
  $meet  = Get-CsTeamsMeetingPolicy  -Identity Global

  $summary = [PSCustomObject]@{
    Federation_AllowFederatedUsers        = $fed.AllowFederatedUsers
    Federation_UsingAllowAllKnownDomains  = [bool]($fed.AllowedDomains -and $fed.AllowedDomains.Domain -eq 'AllKnownDomains')
    Federation_AllowedDomains             = if ($fed.AllowedDomainsAsAList) { $fed.AllowedDomainsAsAList } else { @() }
    Calling_AllowPrivateCalling           = $call.AllowPrivateCalling
    Meeting_AllowIPVideo                  = $meet.AllowIPVideo
    Meeting_ScreenSharingMode             = $meet.ScreenSharingMode
    Meeting_AllowParticipantControl       = $meet.AllowParticipantGiveRequestControl
    Meeting_AllowExternalParticipantCtrl  = $meet.AllowExternalParticipantGiveRequestControl
  }

  $summary | Format-List | Out-Host

  if ($OutputJson) {
    $json = $summary | ConvertTo-Json -Depth 6
    $dir = Split-Path -Parent $OutputJson
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    Set-Content -Path $OutputJson -Value $json -Encoding UTF8
  }

  Write-Host "Provisioned: cross-tenant chat/calls + meetings with screen share & remote control." -ForegroundColor Green
  Write-Host "Note: The other tenant must also allow federation and allow control in their meeting policy." -ForegroundColor Yellow
  exit 0
}
catch {
  Write-Error $_.Exception.Message
  exit 1
}