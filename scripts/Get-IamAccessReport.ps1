<#
Get-IamAccessReport.ps1
Creates an identity and access report for a Microsoft Entra ID tenant
using Microsoft Graph PowerShell.
Output: iam-access-report.csv and iam-access-summary.txt (default folder: .\reports)
Permissions (read-only): User.Read.All, Group.Read.All, Directory.Read.All
#>

param(
    [string]$OutputFolder = ".\reports"
)

# 1. Connect to Microsoft Graph with read-only permissions
Connect-MgGraph -Scopes "User.Read.All","Group.Read.All","Directory.Read.All" -NoWelcome

# Make sure the output folder exists
New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null

# 2. Get all users
$users = Get-MgUser -All -Property Id,DisplayName,UserPrincipalName,AccountEnabled,Department,JobTitle,UserType

# 3. Build a lookup of group memberships (user Id -> group names)
$groupLookup = @{}
$groups = Get-MgGroup -All
foreach ($group in $groups) {
    $members = Get-MgGroupMember -GroupId $group.Id -All
    foreach ($member in $members) {
        if (-not $groupLookup.ContainsKey($member.Id)) {
            $groupLookup[$member.Id] = @()
        }
        $groupLookup[$member.Id] += $group.DisplayName
    }
}

# 4. Build a lookup of administrative roles (user Id -> role names)
$roleLookup = @{}
$roles = Get-MgDirectoryRole -All
foreach ($role in $roles) {
    $roleMembers = Get-MgDirectoryRoleMember -DirectoryRoleId $role.Id -All
    foreach ($roleMember in $roleMembers) {
        if (-not $roleLookup.ContainsKey($roleMember.Id)) {
            $roleLookup[$roleMember.Id] = @()
        }
        $roleLookup[$roleMember.Id] += $role.DisplayName
    }
}

# 5. Build one report row per user
$report = foreach ($user in $users) {
    $userGroups = ""
    if ($groupLookup.ContainsKey($user.Id)) {
        $userGroups = $groupLookup[$user.Id] -join "; "
    }
    $userRoles = ""
    if ($roleLookup.ContainsKey($user.Id)) {
        $userRoles = $roleLookup[$user.Id] -join "; "
    }
    [PSCustomObject]@{
        DisplayName       = $user.DisplayName
        UserPrincipalName = $user.UserPrincipalName
        AccountEnabled    = $user.AccountEnabled
        Department        = $user.Department
        JobTitle          = $user.JobTitle
        UserType          = $user.UserType
        Groups            = $userGroups
        AdminRoles        = $userRoles
    }
}

# 6. Export the CSV report
$csvPath = Join-Path $OutputFolder "iam-access-report.csv"
$report | Export-Csv -Path $csvPath -NoTypeInformation

# 7. Audit checks
$totalUsers      = @($report).Count
$disabledUsers   = @($report | Where-Object { $_.AccountEnabled -eq $false })
$disabledInGroup = @($report | Where-Object { $_.AccountEnabled -eq $false -and $_.Groups -ne "" })
$enabledNoGroup  = @($report | Where-Object { $_.AccountEnabled -eq $true -and $_.Groups -eq "" })
$enabledNoDept   = @($report | Where-Object { $_.AccountEnabled -eq $true -and [string]::IsNullOrEmpty($_.Department) })
$adminUsers      = @($report | Where-Object { $_.AdminRoles -ne "" })
$guestUsers      = @($report | Where-Object { $_.UserType -eq "Guest" })

# 8. Write the summary
$summary = @()
$summary += "IAM access report summary"
$summary += "Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
$summary += ""
$summary += "Total users: $totalUsers"
$summary += "Disabled accounts: $($disabledUsers.Count)"
$summary += "Users with administrative roles: $($adminUsers.Count)"
$summary += "Guest users: $($guestUsers.Count)"
$summary += ""
$summary += "Audit flags"
$summary += "- Disabled accounts that still have group access: $($disabledInGroup.Count)"
foreach ($item in $disabledInGroup) { $summary += "    $($item.DisplayName) ($($item.Groups))" }
$summary += "- Enabled accounts with no group membership: $($enabledNoGroup.Count)"
foreach ($item in $enabledNoGroup) { $summary += "    $($item.DisplayName)" }
$summary += "- Enabled accounts with no department set: $($enabledNoDept.Count)"
foreach ($item in $enabledNoDept) { $summary += "    $($item.DisplayName)" }

$summaryPath = Join-Path $OutputFolder "iam-access-summary.txt"
$summary | Set-Content -Path $summaryPath
$summary

Write-Host ""
Write-Host "Report saved to $csvPath"
Write-Host "Summary saved to $summaryPath"

Disconnect-MgGraph | Out-Null