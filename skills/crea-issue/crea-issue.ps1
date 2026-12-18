<#
.SYNOPSIS
    Creates a GitHub issue through the REST API, with the token Git Credential Manager already holds.
.DESCRIPTION
    No gh, no SSH: the token comes from `git credential fill` for github.com and is never printed.
    -DryRun checks token, repository and issue type, prints the payload and creates nothing.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Title,
    [Parameter(Mandatory)] [string] $BodyFile,
    # Issue type as named by the template frontmatter (bug, feature, task); matched case-insensitively.
    [string] $Type,
    [string[]] $Labels,
    [string[]] $Assignees,
    # Milestone title; must already exist on the repository (open or closed).
    [string] $Milestone,
    # owner/name; default: the origin remote of the current repository.
    [string] $Repo,
    [switch] $DryRun
)

$ErrorActionPreference = 'Stop'

if (-not $Repo) {
    $url = git remote get-url origin
    if ($url -notmatch 'github\.com[:/](?<repo>[^/]+/[^/]+?)(\.git)?$') { throw "origin is not a GitHub remote: $url" }
    $Repo = $Matches.repo
}
$owner = $Repo.Split('/')[0]

if (-not (Test-Path $BodyFile)) { throw "Body file not found: $BodyFile" }
# Not Get-Content -Raw: in Windows PowerShell its string carries PSPath & co., which ConvertTo-Json
# serializes as an object and GitHub rejects ("body is not a string").
$body = [IO.File]::ReadAllText((Resolve-Path $BodyFile).ProviderPath, [Text.Encoding]::UTF8)

$env:GIT_TERMINAL_PROMPT = '0'
# Windows PowerShell sends a BOM ahead of stdin when the console input encoding is UTF-8 with BOM,
# and git then rejects the request ("missing protocol field"): switch to BOM-less UTF-8 meanwhile.
$prevEncoding = [Console]::InputEncoding
[Console]::InputEncoding = New-Object System.Text.UTF8Encoding $false
try {
    $psi = New-Object System.Diagnostics.ProcessStartInfo 'git', 'credential fill'
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $proc = [System.Diagnostics.Process]::Start($psi)
    $proc.StandardInput.Write("protocol=https`nhost=github.com`n`n")
    $proc.StandardInput.Close()
    $cred = $proc.StandardOutput.ReadToEnd() -split "`r?`n"
    $proc.WaitForExit()
}
finally { [Console]::InputEncoding = $prevEncoding }
$token = ($cred | Where-Object { $_ -like 'password=*' }) -replace '^password=', ''
if (-not $token) { throw 'No GitHub credential in Git Credential Manager: run `git fetch` once on an HTTPS remote to sign in.' }

$headers = @{
    Authorization          = "Bearer $token"
    Accept                 = 'application/vnd.github+json'
    'X-GitHub-Api-Version' = '2022-11-28'
}
$api = 'https://api.github.com'

$null = Invoke-RestMethod "$api/repos/$Repo" -Headers $headers

if ($Type) {
    # Issue types are defined per organization: map the template name onto the real one.
    try {
        $types = Invoke-RestMethod "$api/orgs/$owner/issue-types" -Headers $headers
        $match = $types | Where-Object { $_.name -ieq $Type } | Select-Object -First 1
        if ($match) { $Type = $match.name }
        else { Write-Warning "Issue type '$Type' not defined in '$owner' (available: $($types.name -join ', ')): created without type."; $Type = $null }
    }
    catch { Write-Warning "Cannot read the issue types of '$owner' ($($_.Exception.Message)): created without type."; $Type = $null }
}

if ($Milestone) {
    # The API wants the milestone number: resolve it from the title, and stop if it does not exist.
    $milestones = Invoke-RestMethod "$api/repos/$Repo/milestones?state=all&per_page=100" -Headers $headers
    $ms = $milestones | Where-Object { $_.title -ieq $Milestone } | Select-Object -First 1
    if (-not $ms) { throw "Milestone '$Milestone' not found in $Repo (available: $($milestones.title -join ', '))." }
    $milestoneNumber = $ms.number
}

$payload = [ordered]@{ title = $Title; body = $body }
if ($Type) { $payload.type = $Type }
if ($Milestone) { $payload.milestone = $milestoneNumber }
if ($Labels) { $payload.labels = @($Labels) }
if ($Assignees) { $payload.assignees = @($Assignees) }
$json = $payload | ConvertTo-Json -Depth 3

if ($DryRun) {
    "DRY RUN - repo $Repo, token ok, nothing created."
    $json
    return
}

$issue = Invoke-RestMethod "$api/repos/$Repo/issues" -Method Post -Headers $headers `
    -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($json))
"#$($issue.number) $($issue.html_url)"
