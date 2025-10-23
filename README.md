# CloudWyze PowerShell Scripts

Centralized, reusable PowerShell automation for MSP operations at CloudWyze across servers, workstations, and Microsoft 365 services.

## Important scope and warnings

- CloudWyze internal use only. These scripts may produce unintended results outside the CloudWyze tenant.
- Do not commit PII or environment-specific values. No customer names, domains, tenant IDs, subscription IDs, phone numbers, or email addresses in scripts.
- No secrets in code or history. Use secure secret stores such as PowerShell SecretManagement or your RMM platform.

## Supported environments

- PowerShell 7.x (preferred) and Windows PowerShell 5.1 where needed.
- Windows execution: Windows 10 or later, Windows Server 2016 or later.
- Cross-platform scripts should avoid OS-specific assumptions.

## Repository layout

- Scripts
  - Server: Windows server roles and operations.
  - Workstation: Endpoint automation, primarily Windows.
  - Microsoft365: Entra, Exchange Online, Teams, Intune, SharePoint Online.
- Modules: Reusable functions and helpers (e.g., CloudWyze.Common).
- Tools: Repo tooling (PII guard, linters).
- Templates: Standardized script and README templates.
- Docs: CONTRIBUTING, SECURITY, and other docs.
- Tests: Pester tests.
- Examples: PII-free usage examples.

## Usage guidelines

- Always run with -WhatIf first for state-changing scripts.
- Scripts must implement ShouldProcess for destructive or tenant-scoped changes.
- Resolve environment-specific values at runtime via:
  - Environment variables
  - Secure vaults (PowerShell SecretManagement)
  - CloudWyze private configuration repository injected at deploy time
- Required modules should be verified and installed at runtime with user confirmation.

## First contribution target

We are preparing for a script to enable Microsoft Teams external access (federation) and related core support features, including cross-tenant chat, calls, meetings, screen sharing, and remote control. Place this script here after structure is in place:
Scripts/Microsoft365/Teams/Enable-TeamsExternalAccess/Enable-TeamsExternalAccess.ps1

## Contributing

- Fork and create a feature branch.
- Follow naming: Verb-Noun.ps1 (e.g., Enable-TeamsExternalAccess.ps1).
- Use the provided Templates/ScriptTemplate.ps1 and Templates/README-Template.md.
- Ensure PSScriptAnalyzer and Pester tests pass. PII scan must pass.
- Open a PR; at least one reviewer must approve.

## Security

- Report vulnerabilities via internal CloudWyze channels.
- Do not include secrets. Rotate any suspected secrets immediately.

## Disclaimer

Provided as-is without warranties or guarantees. Use only within CloudWyze-controlled environments.