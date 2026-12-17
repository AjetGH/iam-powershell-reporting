# Scripts

## Get-IamAccessReport.ps1

Creates an identity and access report for a Microsoft Entra ID tenant using Microsoft Graph PowerShell.

### What it does
1. Connects to Microsoft Graph with read-only permissions.
2. Reads every user and their account status, department, job title and user type.
3. Reads every group and its members, then builds a lookup of the groups each user belongs to.
4. Reads the directory roles and their members, then builds a lookup of each user's administrative roles.
5. Writes one row per user to a CSV report.
6. Writes a short summary with audit flags.

### Output
| File | Contents |
|---|---|
| iam-access-report.csv | DisplayName, UserPrincipalName, AccountEnabled, Department, JobTitle, UserType, Groups, AdminRoles |
| iam-access-summary.txt | Totals and audit flags |

### Audit flags
| Flag | Why it matters |
|---|---|
| Disabled accounts that still have group access | Leavers should lose access when disabled |
| Enabled accounts with no group membership | May have been missed during onboarding, or may be admin accounts |
| Enabled accounts with no department | Incomplete records are harder to review |

Flags are questions to investigate, not verdicts. Administrative accounts often have no department or group, so they appear as expected false positives.

### Requirements
- Windows PowerShell 5.1 or PowerShell 7
- Modules: Microsoft.Graph.Authentication, Microsoft.Graph.Users, Microsoft.Graph.Groups, Microsoft.Graph.Identity.DirectoryManagement
- An account that can consent to these read-only permissions: User.Read.All, Group.Read.All, Directory.Read.All

### How to run
```
Install-Module Microsoft.Graph.Authentication,Microsoft.Graph.Users,Microsoft.Graph.Groups,Microsoft.Graph.Identity.DirectoryManagement -Scope CurrentUser
powershell -ExecutionPolicy Bypass -File .\Get-IamAccessReport.ps1
```
Sign in with an admin account when the browser opens. Reports are saved to the `reports` folder by default. Use `-OutputFolder` to choose another location.

### Notes
- The script is read-only and changes nothing in the tenant.
- Real output contains real names and domains. The files in this repository's `reports` folder are sanitized examples.
- Last sign-in data is not included because it needs a paid Entra license.
