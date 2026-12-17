# IAM Reporting with PowerShell and Microsoft Graph

PowerShell scripts that report on identity and access in a Microsoft Entra ID tenant: account status, department, group membership and administrative roles. Built to support access audits.

**Status:** In progress

## What it will do
- Connect to Microsoft Graph with read-only permissions
- List every user with account status, department, job title, groups and admin roles
- Export the results as a CSV report
- Produce a short summary with audit flags (for example, disabled accounts that still have group access)

## Plan and progress
- [x] Installed the Microsoft Graph PowerShell modules
- [x] Connected to my Entra tenant with read-only permissions
- [x] Listed users with a first one-line query
- [ ] Built the full report script
- [ ] Exported the CSV report and summary
- [ ] Added sample data and example reports (with personal details removed)
- [ ] Documented how to run it

## Folder layout
| Folder | Contents |
|---|---|
| scripts/ | PowerShell scripts |
| data/ | Sample input data |
| reports/ | Example output reports (sanitized) |

## Requirements
- Windows PowerShell 5.1 or PowerShell 7
- Microsoft Graph PowerShell modules (Authentication, Users, Groups, Identity.DirectoryManagement)
- An Entra ID tenant and an admin account that can consent to read-only permissions

## Troubleshooting log
(add each problem and how I fixed it)

## What I learned
(to be written at the end)
