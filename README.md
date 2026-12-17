# IAM Reporting with PowerShell and Microsoft Graph

PowerShell scripts that report on identity and access in a Microsoft Entra ID tenant: account status, department, group membership and administrative roles. Built to support access audits.

**Status:** Completed

## What it will do
- Connect to Microsoft Graph with read-only permissions
- List every user with account status, department, job title, groups and admin roles
- Export the results as a CSV report
- Produce a short summary with audit flags (for example, disabled accounts that still have group access)

## Plan and progress
- [x] Installed the Microsoft Graph PowerShell modules
- [x] Connected to my Entra tenant with read-only permissions
- [x] Listed users with a first one-line query
- [x] Built the full report script
- [x] Exported the CSV report and summary
- [x] Added sample data and example reports (with personal details removed)
- [x] Documented how to run it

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

## Example findings
The audit flags in the example report are expected for this tenant:
- Lab Admin and Subscription Owner have no group membership and no department. They are administrative accounts, not department staff, so I treated these as false positives. In a real tenant I would confirm that admin accounts are tracked separately and reviewed more often.
- No disabled account still has group access, which confirms the leaver process worked.

## Troubleshooting log
| Problem | Cause | Fix |
|---|---|---|
| The report included my personal subscription account, with my real email address | The account that created the Azure subscription also exists as a user in the tenant | Replaced the tenant domain and the account's name and username with generic values in the example files before publishing, and kept the original output off GitHub |
| Audit flags listed the admin accounts as "no group" and "no department" | Admin accounts normally sit outside department groups, so these are false positives | Documented them as expected findings, and noted that real tenants should track admin accounts separately and review them more often |
| Needed to sign in with the lab admin account, not my personal account | My personal account owns the subscription but isn't a normal user in the tenant | Signed in as the lab admin user and approved the read-only permissions |

## What I learned
- **Use the least privilege that works.** The script connects with read-only Microsoft Graph permissions (User.Read.All, Group.Read.All, Directory.Read.All), so it can report on the tenant but can't change anything.
- **Build lookups instead of querying per user.** The script reads each group's members once and builds a lookup table of group names by user. This is faster and simpler than asking Graph for every user's groups separately. The same approach works for admin roles.
- **An audit flag is a question, not a verdict.** My report flagged two admin accounts for having no group or department. A human has to judge whether that's a real problem, and here it wasn't.
- **A clean result still has value.** The report showed no disabled account with group access, which confirmed my leaver process in the Entra lab worked.
- **Reports can leak real data.** The raw output contained my real email address and tenant domain, so I sanitized the example files before publishing them and kept the originals off GitHub.
- **Scripts need documentation.** A README with requirements, how to run, folder layout and example output makes the project usable by someone else.
