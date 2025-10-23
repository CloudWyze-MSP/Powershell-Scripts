[CmdletBinding()]
param(
    [string[]]$Path = @('Scripts','Modules'),
    [string[]]$Include = @('*.ps1','*.psm1','*.psd1'),
    [string[]]$ExcludePatterns = @('Templates','Tests','.github')
)

$patterns = @(
    @{ Name = 'EmailPattern'; Pattern = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'; Severity = 'Error' },
    @{ Name = 'PhonePattern'; Pattern = '\(?\d{3}\)?[\s.-]\d{3}[\s.-]\d{4}'; Severity = 'Warning' },
    @{ Name = 'SecretAssignment'; Pattern = '(password|passwd|pwd|clientsecret|apikey)\s*=\s*["''][^"'']{5,}["'']'; Severity = 'Error' },
    @{ Name = 'CloudWyzeDomainInScripts'; Pattern = 'cloudwyze\.com'; Severity = 'Error' }
)

$here = Resolve-Path .
$files = foreach ($p in $Path) {
    if (Test-Path $p) {
        Get-ChildItem -Path $p -Recurse -File -Include $Include -ErrorAction SilentlyContinue
    }
}

$violations = @()
foreach ($file in $files) {
    $rel = $file.FullName.Replace($here.Path + [IO.Path]::DirectorySeparatorChar,'')
    if ($ExcludePatterns | Where-Object { $rel -match $_ }) { continue }
    $content = Get-Content -Raw -LiteralPath $file.FullName
    foreach ($pat in $patterns) {
        $matches = [regex]::Matches($content, $pat.Pattern)
        if ($matches.Count -gt 0) {
            $violations += [PSCustomObject]@{
                File = $rel
                Rule = $pat.Name
                Count = $matches.Count
            }
        }
    }
}

if ($violations.Count -gt 0) {
    Write-Host 'PII scan found potential issues:' -ForegroundColor Red
    $violations | Sort-Object File, Rule | Format-Table -AutoSize | Out-String | Write-Output
    throw 'PII or company identifiers found in source. Remove before merging.'
} else {
    Write-Host 'PII scan passed.' -ForegroundColor Green
}