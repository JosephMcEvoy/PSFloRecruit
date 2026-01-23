# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 0.1.x   | :white_check_mark: |

## Reporting a Vulnerability

**DO NOT** create public GitHub issues for security vulnerabilities.

To report a security vulnerability:

1. **Email**: Send details to security@yourdomain.com (or use GitHub Security Advisories)
2. **GitHub Security Advisories**: Use the [private vulnerability reporting](https://github.com/yourusername/psflorecruit/security/advisories/new) feature
3. **Expected Response**: We aim to respond within 48 hours

Please include:
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

## Security Best Practices

### Credential Management

**ALWAYS use SecureString parameters in production:**

```powershell
# Good - Secure
$password = Read-Host -AsSecureString -Prompt "Enter Password"
Connect-FloRecruit -OrganizationName "myorg" -Email "admin@myorg.com" -Password $password

# Bad - Insecure (only use for testing)
Connect-FloRecruit -OrganizationName "myorg" -Email "admin@myorg.com" -PasswordPlainText "MyPassword123"
```

**Never commit credentials to source control:**

```powershell
# .gitignore already excludes these patterns
*credentials*
*secrets*
*.key
```

**Store credentials securely using Windows Data Protection API (DPAPI):**

```powershell
# Save credentials (encrypted to your user account)
$password = Read-Host -AsSecureString -Prompt "Enter Password"
$password | Export-Clixml -Path "$env:USERPROFILE\.florecruit\creds.xml"

# Load later (only works on same machine, same user)
$password = Import-Clixml -Path "$env:USERPROFILE\.florecruit\creds.xml"
Connect-FloRecruit -OrganizationName "myorg" -Email "admin@myorg.com" -Password $password
```

**Use secrets management for production:**

- Azure Key Vault
- AWS Secrets Manager
- HashiCorp Vault
- 1Password CLI
- CyberArk

Example with Azure Key Vault:

```powershell
# Store in Key Vault
$password = Read-Host -AsSecureString
Set-AzKeyVaultSecret -VaultName "MyVault" -Name "FloRecruitPassword" -SecretValue $password

# Retrieve from Key Vault
$secret = Get-AzKeyVaultSecret -VaultName "MyVault" -Name "FloRecruitPassword"
Connect-FloRecruit -OrganizationName "myorg" -Email "admin@myorg.com" -Password $secret.SecretValue
```

### Token Security

**Tokens are stored in memory only:**
- Tokens are NOT written to disk
- Tokens are cleared when calling `Disconnect-FloRecruit`
- Tokens automatically refresh before expiry

**Always disconnect when done:**

```powershell
try {
    Connect-FloRecruit -OrganizationName "myorg" -Email "admin@myorg.com" -Password $password

    # Do work...
    Get-FloRecruitJobApplication -All
}
finally {
    # Always disconnect to clear credentials from memory
    Disconnect-FloRecruit
}
```

### MFA Secret Storage

**MFA secrets are extremely sensitive:**

```powershell
# Store MFA secret securely
$mfaSecret = Read-Host -AsSecureString -Prompt "Enter MFA Secret"
$mfaSecret | Export-Clixml -Path "$env:USERPROFILE\.florecruit\mfa.xml"

# Load and use
$mfaSecret = Import-Clixml -Path "$env:USERPROFILE\.florecruit\mfa.xml"
Connect-FloRecruit -OrganizationName "myorg" -Email "admin@myorg.com" -Password $password -MFASecret $mfaSecret
```

**Consider using authenticator apps instead:**
- MFA secrets should ideally remain in authenticator apps
- Only store MFA secrets if absolutely necessary for automation

### Network Security

**All API calls use HTTPS/TLS:**
- Certificate validation is enforced
- No support for self-signed certificates in production

**Proxy support:**

```powershell
# Configure proxy if needed
$proxyUri = "http://proxy.company.com:8080"
$env:HTTP_PROXY = $proxyUri
$env:HTTPS_PROXY = $proxyUri
```

### Logging and Debugging

**Verbose output is safe:**

```powershell
# Verbose mode does NOT log credentials
Connect-FloRecruit -OrganizationName "myorg" -Email "admin@myorg.com" -Password $password -Verbose
```

**Be careful when sharing logs:**
- Verbose output includes URLs and request counts
- Does NOT include passwords, tokens, or MFA secrets
- Review logs before sharing publicly

### Script Security

**Use constrained language mode for untrusted scripts:**

```powershell
# Run in constrained language mode
$ExecutionContext.SessionState.LanguageMode = 'ConstrainedLanguage'
```

**Sign your scripts:**

```powershell
# Sign script with code signing certificate
Set-AuthenticodeSignature -FilePath "MyScript.ps1" -Certificate $cert
```

### Automation Security

**For scheduled tasks and automation:**

1. Use service accounts with minimal permissions
2. Store credentials in secure credential stores
3. Use Windows Credential Manager or equivalent
4. Rotate credentials regularly
5. Monitor for unusual API activity

Example with Windows Credential Manager:

```powershell
# Store credential (one-time setup)
$credential = Get-Credential
$credential | Export-Clixml -Path "$env:USERPROFILE\.florecruit\cred.xml"

# Use in scheduled task
$credential = Import-Clixml -Path "$env:USERPROFILE\.florecruit\cred.xml"
Connect-FloRecruit -OrganizationName "myorg" -Email $credential.UserName -Password $credential.Password
```

## Compliance

**Data Handling:**
- This module does NOT cache or store PII
- All data is retrieved directly from the FloRecruit API
- No local database or file storage
- Data is only held in memory during script execution

**GDPR Compliance:**
- Follows data minimization principles
- No unnecessary data retention
- Credentials cleared from memory on disconnect

**Audit Logging:**
- Use `-Verbose` flag for audit trails
- Consider logging to SIEM systems for compliance

## Known Security Considerations

1. **PowerShell Execution Policy**: This module requires scripts to be executable. Use appropriate execution policies:
   - Development: `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned`
   - Production: Use signed scripts with `AllSigned` policy

2. **Memory Dumps**: Credentials in SecureString are more secure but not completely immune to memory dumps. On highly sensitive systems:
   - Use hardware security modules (HSM)
   - Implement additional access controls
   - Monitor for suspicious activity

3. **Rate Limiting**: The 1000 requests per 5 minutes limit helps prevent abuse but can be reached in normal operations with large datasets.

## Security Updates

Security updates will be released as patch versions (e.g., 0.1.1, 0.1.2) and announced via:
- GitHub Security Advisories
- Release notes
- PowerShell Gallery update notifications

## Contact

For security concerns or questions:
- Email: security@yourdomain.com
- GitHub: [Security Advisories](https://github.com/yourusername/psflorecruit/security/advisories)
