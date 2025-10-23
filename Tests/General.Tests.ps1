Import-Module Pester -ErrorAction SilentlyContinue

Describe 'Repository hygiene' {
    It 'PII scan passes for Scripts and Modules' {
        { & "$PSScriptRoot/../Tools/Detect-PII.ps1" -Path "$PSScriptRoot/../Scripts","$PSScriptRoot/../Modules" } | Should -Not -Throw
    }
}