# 01 | Directory preparation

**Host:** authorized AD administration workstation or DC with AD PowerShell module. **Change scope:** lab groups and test users only unless approved.

1. Verify the existing domain, time synchronization, DC resolution and group policy status. Run [01-Inspect-Directory.ps1](../powershell/01-Inspect-Directory.ps1).
2. Create a dedicated test OU using AD Users and Computers, or the approved organizational structure. Use [02-New-LabGroups.ps1](../powershell/02-New-LabGroups.ps1) to create two example security groups in that OU. Add test users explicitly; review nested memberships and policy ordering.
3. Review the effective domain and any fine-grained password policy before designing the portal checks.

```powershell
Get-ADDefaultDomainPasswordPolicy
Get-ADUserResultantPasswordPolicy -Identity 'lab.user'
Get-ADPrincipalGroupMembership -Identity 'lab.user' | Select-Object Name
```

A null resultant fine-grained policy means the default domain policy applies. The portal's feedback checks should match the approved AD policy as closely as possible; AD remains authoritative for history and complexity. Do not weaken production password policy for wireless compatibility. Password creation/change, reset and account lockout are separate operations. Test the first-login and expired-password workflow on each relevant platform; PEAP clients do not uniformly support password changes during authentication.

Create a separate non-admin LDAP lookup account in the lab when required by SSP. No Reset Password delegation for the change-only workflow. Review directory ACLs and prevent unnecessary interactive sign-in; keep credentials in a protected local secret store. Do not create test accounts with shared or published passwords.

**Gate:** valid test identity, group mapping reviewed, default/effective password policy documented privately, and no broad changes to existing users.
