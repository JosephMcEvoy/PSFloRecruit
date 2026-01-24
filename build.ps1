#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Build and test script for PSFloRecruit module.

.DESCRIPTION
    This script provides tasks for building, testing, and validating the PSFloRecruit module.
    It can be used locally or in CI/CD pipelines.

.PARAMETER Task
    The task to run. Valid values: Test, Analyze, Validate, Clean, All

.PARAMETER CodeCoverage
    Enable code coverage analysis.

.EXAMPLE
    .\build.ps1 -Task Test
    Runs Pester tests.

.EXAMPLE
    .\build.ps1 -Task All -CodeCoverage
    Runs all validation tasks with code coverage.
#>

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateSet('Test', 'Analyze', 'Validate', 'Clean', 'All')]
    [string]$Task = 'Test',

    [Parameter()]
    [switch]$CodeCoverage
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# Module paths
$ModuleRoot = $PSScriptRoot
$ModuleName = 'PSFloRecruit'
$ModulePath = Join-Path $ModuleRoot $ModuleName
$ManifestPath = Join-Path $ModulePath "$ModuleName.psd1"
$TestPath = Join-Path $ModulePath 'Tests'

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  PSFloRecruit Build Script" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

function Invoke-Clean {
    Write-Host "Cleaning build artifacts..." -ForegroundColor Yellow

    $artifactsToRemove = @(
        'testResults.xml'
        'coverage.xml'
        '*.nupkg'
    )

    foreach ($artifact in $artifactsToRemove) {
        Get-ChildItem -Path $ModuleRoot -Filter $artifact -Recurse -ErrorAction SilentlyContinue |
            Remove-Item -Force -ErrorAction SilentlyContinue
    }

    Write-Host "✓ Clean completed" -ForegroundColor Green
}

function Invoke-Validate {
    Write-Host "Validating module manifest..." -ForegroundColor Yellow

    try {
        $manifest = Test-ModuleManifest -Path $ManifestPath -ErrorAction Stop

        Write-Host "✓ Module manifest is valid" -ForegroundColor Green
        Write-Host "  Module Name: $($manifest.Name)" -ForegroundColor Gray
        Write-Host "  Version: $($manifest.Version)" -ForegroundColor Gray
        Write-Host "  Author: $($manifest.Author)" -ForegroundColor Gray
        Write-Host "  PowerShell Version: $($manifest.PowerShellVersion)" -ForegroundColor Gray

        return $true
    }
    catch {
        Write-Error "Module manifest validation failed: $_"
        return $false
    }
}

function Invoke-Analyze {
    Write-Host "Running PSScriptAnalyzer..." -ForegroundColor Yellow

    # Install PSScriptAnalyzer if not present
    if (-not (Get-Module -ListAvailable -Name PSScriptAnalyzer)) {
        Write-Host "Installing PSScriptAnalyzer..." -ForegroundColor Gray
        Install-Module -Name PSScriptAnalyzer -Force -Scope CurrentUser -SkipPublisherCheck
    }

    Import-Module PSScriptAnalyzer

    $results = Invoke-ScriptAnalyzer -Path $ModulePath -Recurse -Settings PSGallery

    if ($results) {
        $results | Format-Table -AutoSize

        $errors = $results | Where-Object Severity -eq 'Error'
        $warnings = $results | Where-Object Severity -eq 'Warning'
        $information = $results | Where-Object Severity -eq 'Information'

        Write-Host "`nAnalysis Summary:" -ForegroundColor Cyan
        Write-Host "  Errors: $($errors.Count)" -ForegroundColor $(if ($errors.Count -gt 0) { 'Red' } else { 'Green' })
        Write-Host "  Warnings: $($warnings.Count)" -ForegroundColor $(if ($warnings.Count -gt 0) { 'Yellow' } else { 'Green' })
        Write-Host "  Information: $($information.Count)" -ForegroundColor Gray

        if ($errors.Count -gt 0) {
            throw "PSScriptAnalyzer found $($errors.Count) error(s)"
        }

        return $warnings.Count -eq 0
    }
    else {
        Write-Host "✓ No PSScriptAnalyzer issues found" -ForegroundColor Green
        return $true
    }
}

function Invoke-Test {
    Write-Host "Running Pester tests..." -ForegroundColor Yellow

    # Install Pester if not present or wrong version
    $pester = Get-Module -ListAvailable -Name Pester | Sort-Object Version -Descending | Select-Object -First 1
    if (-not $pester -or $pester.Version -lt [version]'5.0.0') {
        Write-Host "Installing Pester 5.x..." -ForegroundColor Gray
        Install-Module -Name Pester -Force -Scope CurrentUser -SkipPublisherCheck -MinimumVersion 5.0.0
    }

    Import-Module Pester -MinimumVersion 5.0.0

    # Configure Pester
    $config = New-PesterConfiguration
    $config.Run.Path = $TestPath
    $config.Run.Exit = $false
    $config.TestResult.Enabled = $true
    $config.TestResult.OutputPath = Join-Path $ModuleRoot 'testResults.xml'
    $config.TestResult.OutputFormat = 'NUnitXml'
    $config.Output.Verbosity = 'Detailed'

    if ($CodeCoverage) {
        $config.CodeCoverage.Enabled = $true
        $config.CodeCoverage.Path = "$ModulePath/**/*.ps1"
        $config.CodeCoverage.OutputPath = Join-Path $ModuleRoot 'coverage.xml'
        $config.CodeCoverage.OutputFormat = 'JaCoCo'
    }

    # Run tests
    $result = Invoke-Pester -Configuration $config

    # Display summary
    Write-Host "`nTest Summary:" -ForegroundColor Cyan
    Write-Host "  Total: $($result.TotalCount)" -ForegroundColor Gray
    Write-Host "  Passed: $($result.PassedCount)" -ForegroundColor Green
    Write-Host "  Failed: $($result.FailedCount)" -ForegroundColor $(if ($result.FailedCount -gt 0) { 'Red' } else { 'Green' })
    Write-Host "  Skipped: $($result.SkippedCount)" -ForegroundColor Yellow

    if ($CodeCoverage -and $result.CodeCoverage) {
        $coveragePercent = [math]::Round(($result.CodeCoverage.CoveragePercent), 2)
        Write-Host "  Coverage: $coveragePercent%" -ForegroundColor $(if ($coveragePercent -ge 80) { 'Green' } elseif ($coveragePercent -ge 60) { 'Yellow' } else { 'Red' })
    }

    if ($result.FailedCount -gt 0) {
        throw "Pester tests failed: $($result.FailedCount) test(s) failed"
    }

    return $result.Result -eq 'Passed'
}

# Execute tasks
try {
    switch ($Task) {
        'Clean' {
            Invoke-Clean
        }
        'Validate' {
            $success = Invoke-Validate
            if (-not $success) { exit 1 }
        }
        'Analyze' {
            $success = Invoke-Analyze
            if (-not $success) { exit 1 }
        }
        'Test' {
            $success = Invoke-Test
            if (-not $success) { exit 1 }
        }
        'All' {
            Invoke-Clean
            $validateSuccess = Invoke-Validate
            if (-not $validateSuccess) { exit 1 }

            Write-Host ""
            $analyzeSuccess = Invoke-Analyze
            if (-not $analyzeSuccess) {
                Write-Warning "Analysis completed with warnings"
            }

            Write-Host ""
            $testSuccess = Invoke-Test
            if (-not $testSuccess) { exit 1 }

            Write-Host "`n========================================" -ForegroundColor Green
            Write-Host "  All checks passed!" -ForegroundColor Green
            Write-Host "========================================`n" -ForegroundColor Green
        }
    }

    exit 0
}
catch {
    Write-Host "`n========================================" -ForegroundColor Red
    Write-Host "  Build failed: $_" -ForegroundColor Red
    Write-Host "========================================`n" -ForegroundColor Red
    exit 1
}
