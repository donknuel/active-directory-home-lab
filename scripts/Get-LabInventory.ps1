<#
.SYNOPSIS
    Read-only inventory of the lab.local Active Directory domain.

.DESCRIPTION
    Lists users, groups, privileged group membership, organisational
    units and computer accounts so the directory can be reviewed
    before any changes are made. This script changes nothing and
    never prints passwords.

    Run on the domain controller (or a machine with the AD PowerShell
    module) as a domain administrator.

.EXAMPLE
    .\Get-LabInventory.ps1
#>

[CmdletBinding()]
param()

Import-Module ActiveDirectory -ErrorAction Stop

Write-Host "`n=== Domain ===" -ForegroundColor Cyan
Get-ADDomain | Select-Object Name, DNSRoot, DomainMode, PDCEmulator

Write-Host "`n=== Users ===" -ForegroundColor Cyan
Get-ADUser -Filter * -Properties Enabled, LastLogonDate, PasswordNeverExpires |
    Select-Object Name, SamAccountName, Enabled, LastLogonDate, PasswordNeverExpires |
    Sort-Object SamAccountName |
    Format-Table -AutoSize

Write-Host "`n=== Groups ===" -ForegroundColor Cyan
Get-ADGroup -Filter * |
    Select-Object Name, GroupScope, GroupCategory |
    Sort-Object Name |
    Format-Table -AutoSize

Write-Host "`n=== Domain Admins members (review these) ===" -ForegroundColor Cyan
Get-ADGroupMember "Domain Admins" |
    Select-Object Name, SamAccountName, objectClass |
    Format-Table -AutoSize

Write-Host "`n=== Enterprise Admins members (review these) ===" -ForegroundColor Cyan
Get-ADGroupMember "Enterprise Admins" |
    Select-Object Name, SamAccountName, objectClass |
    Format-Table -AutoSize

Write-Host "`n=== Organisational units ===" -ForegroundColor Cyan
Get-ADOrganizationalUnit -Filter * |
    Select-Object Name, DistinguishedName |
    Format-Table -AutoSize

Write-Host "`n=== Computer accounts ===" -ForegroundColor Cyan
Get-ADComputer -Filter * -Properties LastLogonDate |
    Select-Object Name, Enabled, LastLogonDate |
    Format-Table -AutoSize

Write-Host "`nInventory complete. No changes were made." -ForegroundColor Green
