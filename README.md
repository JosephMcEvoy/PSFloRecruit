# PSFloRecruit

[![Tests](https://github.com/JosephMcEvoy/PSFloRecruit/actions/workflows/test.yml/badge.svg)](https://github.com/JosephMcEvoy/PSFloRecruit/actions/workflows/test.yml)
[![PowerShell Gallery](https://img.shields.io/powershellgallery/v/PSFloRecruit.svg)](https://www.powershellgallery.com/packages/PSFloRecruit)
[![License](https://img.shields.io/github/license/JosephMcEvoy/PSFloRecruit.svg)](LICENSE)

PowerShell module for the FloRecruit HRIS API.

## Features

- JWT authentication with MFA support
- Automatic token refresh
- Rate limiting (1000 requests per 5 minutes) with automatic throttling
- Job application retrieval with filtering
- Pipeline support for chaining cmdlets
- Cross-platform compatibility (PowerShell 5.1 and 7+)

## Installation

### From PowerShell Gallery (once published)

```powershell
Install-Module -Name PSFloRecruit
```

### From Source

```powershell
git clone https://github.com/JosephMcEvoy/psflorecruit.git
Import-Module ./psflorecruit/PSFloRecruit
```

## Authentication

### Basic Authentication

```powershell
# Using SecureString (recommended)
$password = Read-Host -AsSecureString -Prompt "Enter Password"
Connect-FloRecruit -OrganizationName "yourorg" -Email "admin@yourorg.com" -Password $password
```

### With MFA

```powershell
$password = Read-Host -AsSecureString -Prompt "Enter Password"
$mfaSecret = Read-Host -AsSecureString -Prompt "Enter MFA Secret"
Connect-FloRecruit -OrganizationName "yourorg" -Email "admin@yourorg.com" -Password $password -MFASecret $mfaSecret
```

### Session Management

```powershell
# Check session status
Get-FloRecruitSession

# Disconnect (clears credentials from memory)
Disconnect-FloRecruit
```

## Usage Examples

### Retrieve Job Applications

```powershell
# Get all job applications
Get-FloRecruitJobApplication -All

# Get applications with status filter
Get-FloRecruitJobApplication -Status "Hired"

# Get applications by status bucket
Get-FloRecruitJobApplication -StatusBucket "Offered"

# Get applications in date range
$start = Get-Date "2026-01-01"
$end = Get-Date "2026-01-31"
Get-FloRecruitJobApplication -StatusStart $start -StatusEnd $end

# Limit results
Get-FloRecruitJobApplication -Limit 100
```

### Pipeline Support

```powershell
# Filter and select specific applications
Get-FloRecruitJobApplication -StatusBucket "Hired" |
    Where-Object { $_.jobTitle -like "*Engineer*" } |
    Select-Object firstName, lastName, email, startDate

# Export to CSV
Get-FloRecruitJobApplication -All |
    Export-Csv -Path "job-applications.csv" -NoTypeInformation
```

## Available Cmdlets

### Authentication
- `Connect-FloRecruit` - Authenticate to FloRecruit API
- `Disconnect-FloRecruit` - Clear session
- `Get-FloRecruitSession` - Get current session info

### Job Applications
- `Get-FloRecruitJobApplication` - Retrieve job applications with filters

## Rate Limiting

The FloRecruit API allows **1000 requests per 5-minute window**. This module automatically:
- Tracks request count and timing
- Warns when approaching the limit
- Automatically sleeps when the limit is reached
- Resets the counter when entering a new window

You can monitor rate limiting status with:

```powershell
$session = Get-FloRecruitSession
Write-Host "Requests made: $($session.RequestsInWindow)"
Write-Host "Requests remaining: $($session.RequestsRemaining)"
Write-Host "Window resets in: $($session.WindowRemaining)"
```

## Error Handling

The module provides clear error messages for common scenarios:

```powershell
# Not connected
Get-FloRecruitJobApplication
# Error: Not connected to FloRecruit. Use Connect-FloRecruit first.

# Invalid credentials
Connect-FloRecruit -OrganizationName "test" -Email "wrong@email.com" -Password $pw
# Error: FloRecruit API Error (HTTP 401): Authentication failed

# Rate limit exceeded
# Warning: Rate limit reached (1000 requests). Waiting 305 seconds for new window...
```

## Requirements

- PowerShell 5.1 or PowerShell 7+
- FloRecruit admin account credentials
- HRIS API feature enabled (contact FloRecruit support)

## Development and Testing

### Running Tests Locally

Use the build script for comprehensive testing:

```powershell
# Run all tests
.\build.ps1 -Task Test

# Run all tests with code coverage
.\build.ps1 -Task Test -CodeCoverage

# Run PSScriptAnalyzer
.\build.ps1 -Task Analyze

# Validate module manifest
.\build.ps1 -Task Validate

# Run all checks (validate, analyze, test)
.\build.ps1 -Task All

# Clean build artifacts
.\build.ps1 -Task Clean
```

Or run Pester directly:

```powershell
Install-Module -Name Pester -Force -MinimumVersion 5.0.0
Invoke-Pester -Path ./PSFloRecruit/Tests
```

### CI/CD Pipeline

The module uses GitHub Actions for continuous integration:

- **Validation**: Module manifest validation and PSScriptAnalyzer checks
- **Cross-Platform Tests**: Automated Pester tests on Windows, Linux, and macOS
- **Code Coverage**: Coverage reports generated for all platforms
- **Test Summary**: Aggregated test results in workflow summary

Tests run automatically on:
- Pull requests to `main`, `master`, or `dev` branches
- Pushes to `main`, `master`, or `dev` branches
- Manual workflow dispatch

## Security

See [SECURITY.md](SECURITY.md) for security best practices and credential management guidance.

## Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see [LICENSE](LICENSE) for details.

## Support

For issues and feature requests, please use the [GitHub issue tracker](https://github.com/JosephMcEvoy/psflorecruit/issues).

For FloRecruit API questions, contact FloRecruit support.
