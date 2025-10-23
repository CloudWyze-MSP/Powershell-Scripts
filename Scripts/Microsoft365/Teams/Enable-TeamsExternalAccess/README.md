# Enable Teams External Access (Federation)

Purpose:
Enable Microsoft Teams external access (federation) and core support capabilities including cross-tenant chat, calls, meetings, screen sharing, and remote control.

Expected script path:
Scripts/Microsoft365/Teams/Enable-TeamsExternalAccess/Enable-TeamsExternalAccess.ps1

Prerequisites:
- Modules: MicrosoftTeams module current version or Microsoft Graph modules for Teams admin settings.
- Roles: Teams Administrator or higher with appropriate privileges.
- Tenant connectivity with delegated or app-only auth as permitted by policy.

Guidelines:
- Implement ShouldProcess and support -WhatIf.
- No PII or tenant-specific values in code. Resolve any tenant IDs or domains at runtime via secure configuration.
- Log actions and outcomes to console. Avoid writing logs to disk unless required by automation.
- Prefer idempotent operations: safe to re-run without unintended additional changes.

High-level settings to consider:
- Tenant federation configuration to allow federated users
- Appropriate policies to enable chat, meetings, voice, screen sharing, and remote control
- Ensure policy assignments propagate to users and meetings as needed

Usage:
pwsh -File Scripts/Microsoft365/Teams/Enable-TeamsExternalAccess/Enable-TeamsExternalAccess.ps1 -WhatIf