# Contributing

- Create a feature branch from main.
- Use Verb-Noun.ps1 naming.
- Start from Templates/ScriptTemplate.ps1.
- Implement ShouldProcess and support -WhatIf.
- Resolve environment-specific values at runtime via secure config.
- Run:
  - Invoke-ScriptAnalyzer with repo settings
  - Invoke-Pester -CI
  - Tools/Detect-PII.ps1
- Open a PR and request review from the CloudWyze maintainers.