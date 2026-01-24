# Contributing to PSFloRecruit

Thank you for your interest in contributing to PSFloRecruit! This document provides guidelines and information for contributors.

## Getting Started

1. **Fork the repository** on GitHub
2. **Clone your fork** locally:
   ```powershell
   git clone https://github.com/YOUR-USERNAME/PSFloRecruit.git
   cd PSFloRecruit
   ```
3. **Create a feature branch**:
   ```powershell
   git checkout -b feature/your-feature-name
   ```

## Development Workflow

### Prerequisites

- PowerShell 5.1 or PowerShell 7+
- Git
- A code editor (VS Code recommended)

### Setting Up Your Development Environment

1. Install required modules:
   ```powershell
   Install-Module -Name Pester -Force -MinimumVersion 5.0.0
   Install-Module -Name PSScriptAnalyzer -Force
   ```

2. Import the module for testing:
   ```powershell
   Import-Module .\PSFloRecruit\PSFloRecruit.psd1 -Force
   ```

### Making Changes

1. **Write code** following PowerShell best practices
2. **Add tests** for new functionality in `PSFloRecruit/Tests/`
3. **Update documentation**:
   - Add comment-based help to functions
   - Update `README.md` if adding features
   - Update `en-US/about_PSFloRecruit.help.txt` for major features

### Code Standards

#### PowerShell Style Guide

- Use **PascalCase** for function names (e.g., `Get-FloRecruitJobApplication`)
- Use **approved verbs** (Get, Set, New, Remove, etc.)
- Use **full parameter names** (avoid aliases)
- Include **comment-based help** for all public functions
- Follow **PowerShell Gallery requirements**

#### Function Template

```powershell
function Verb-FloRecruitNoun {
    <#
    .SYNOPSIS
        Brief description.

    .DESCRIPTION
        Detailed description.

    .PARAMETER ParameterName
        Parameter description.

    .EXAMPLE
        Verb-FloRecruitNoun -ParameterName "value"
        Example description.

    .OUTPUTS
        Output type description.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ParameterName
    )

    # Implementation
}
```

### Testing Your Changes

#### Local Testing

Run the build script to validate your changes:

```powershell
# Run all validation checks
.\build.ps1 -Task All

# Run specific tasks
.\build.ps1 -Task Test
.\build.ps1 -Task Analyze
.\build.ps1 -Task Validate

# Run with code coverage
.\build.ps1 -Task Test -CodeCoverage
```

#### Writing Tests

Add tests to `PSFloRecruit/Tests/PSFloRecruit.Tests.ps1`:

```powershell
Describe 'Your-NewFunction' {
    BeforeAll {
        # Setup code
        Mock Invoke-WebRequest {
            # Mock implementation
        } -ModuleName PSFloRecruit
    }

    It 'Should do something' {
        $result = Your-NewFunction -Parameter "value"
        $result | Should -Not -BeNullOrEmpty
    }

    It 'Should handle errors' {
        { Your-NewFunction -Parameter $null } | Should -Throw
    }
}
```

### CI/CD Pipeline

All pull requests automatically trigger the CI/CD pipeline:

#### Validation Job
- ✅ Module manifest validation
- ✅ PSScriptAnalyzer code quality checks

#### Test Jobs (Cross-Platform)
- ✅ Windows (PowerShell 7)
- ✅ Linux (PowerShell 7)
- ✅ macOS (PowerShell 7)

Each platform runs:
- Pester unit tests
- Code coverage analysis
- Integration tests

#### Requirements for Merge

- ✅ All tests pass on all platforms
- ✅ No PSScriptAnalyzer errors
- ✅ Code coverage maintained or improved
- ✅ PR approved by maintainer

## Submitting Changes

### Commit Messages

Use clear, descriptive commit messages:

```
Add support for job posting retrieval

- Implement Get-FloRecruitJobPosting cmdlet
- Add Pester tests for new cmdlet
- Update README with usage examples
- Add help documentation
```

Follow the [Conventional Commits](https://www.conventionalcommits.org/) format when appropriate:

- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `test:` Test updates
- `refactor:` Code refactoring
- `chore:` Maintenance tasks

### Creating a Pull Request

1. **Push your branch** to your fork:
   ```powershell
   git push origin feature/your-feature-name
   ```

2. **Create a Pull Request** on GitHub:
   - Base: `dev` (not `main`)
   - Provide a clear title and description
   - Reference any related issues
   - Include test results if relevant

3. **PR Description Template**:
   ```markdown
   ## Summary
   Brief description of changes

   ## Changes
   - List of changes
   - Another change

   ## Test Plan
   - [ ] Tested locally on Windows/Linux/macOS
   - [ ] All tests pass (`.\build.ps1 -Task All`)
   - [ ] Added tests for new functionality
   - [ ] Updated documentation

   ## Related Issues
   Closes #123
   ```

4. **Wait for CI/CD** checks to complete
5. **Address review feedback** if requested
6. **Merge** will be performed by maintainers

## Branch Strategy

- `main` - Stable releases only
- `dev` - Active development branch (target for PRs)
- `feature/*` - Feature branches
- `fix/*` - Bug fix branches

## Code Review Process

1. **Automated checks** run first (CI/CD)
2. **Maintainer review** of code and design
3. **Feedback** provided via PR comments
4. **Approval** and merge by maintainer
5. **Release** on next version bump

## Additional Guidelines

### Security

- Never commit credentials or API keys
- Use `SecureString` for sensitive parameters
- Review [SECURITY.md](SECURITY.md) for security practices

### Performance

- Use pipelines efficiently
- Avoid unnecessary API calls
- Respect rate limiting
- Use `-All` parameter for pagination

### Documentation

- Update help files for new features
- Include practical examples
- Document breaking changes
- Update version in manifest

### Versioning

We use [Semantic Versioning](https://semver.org/):

- **MAJOR** version for incompatible API changes
- **MINOR** version for new functionality (backwards compatible)
- **PATCH** version for bug fixes (backwards compatible)

Version updates are handled by maintainers during release.

## Getting Help

- **Questions**: Open a [GitHub Discussion](https://github.com/JosephMcEvoy/PSFloRecruit/discussions)
- **Bugs**: Open a [GitHub Issue](https://github.com/JosephMcEvoy/PSFloRecruit/issues)
- **Chat**: Check if there's a Slack/Discord community

## Recognition

Contributors are recognized in:
- Release notes
- GitHub contributors page
- Special acknowledgments for significant contributions

## License

By contributing, you agree that your contributions will be licensed under the same license as the project (see [LICENSE](LICENSE)).

---

Thank you for contributing to PSFloRecruit! 🎉
