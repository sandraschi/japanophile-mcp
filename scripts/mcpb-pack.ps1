#Requires -Version 5.1
# Syncs this repo's data files into mcpb/assets, then runs the fleet pack script, which
# stages src, checks a clean start and writes dist\<name>-v<version>.mcpb.
$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Assets = Join-Path $RepoRoot 'mcpb\assets'
$sources = @{
    seed      = 'assets\seed'
    knowledge = 'assets\knowledge'
    language  = 'assets\language'
    games     = 'assets\games'
    skills    = 'skills'
}
foreach ($name in $sources.Keys) {
    $dst = Join-Path $Assets $name
    if (Test-Path -LiteralPath $dst) { Remove-Item -LiteralPath $dst -Recurse -Force }
    Copy-Item -LiteralPath (Join-Path $RepoRoot $sources[$name]) -Destination $dst -Recurse -Force
}
Get-ChildItem $Assets -Recurse -File | Where-Object { $_.Name -match '\.(bak|orig|rej)' } | Remove-Item -Force

$ReposRoot = if ($env:FLEET_REPOS_ROOT) { $env:FLEET_REPOS_ROOT } else { 'D:\Dev\repos' }
& (Join-Path $ReposRoot 'mcp-central-docs\scripts\fleet-mcpb-pack.ps1') -RepoRoot $RepoRoot
