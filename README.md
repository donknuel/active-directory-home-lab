# Active Directory Home Lab

A hands-on Active Directory lab built in VirtualBox to practise domain
administration, DNS, identity management and security monitoring in an
isolated environment.

> Status: in progress. The domain controller baseline is built and
> verified; client join, Group Policy hardening and SIEM forwarding are
> the next phases. This README is updated as each phase is completed —
> nothing is listed as done until it has been tested.

## Lab design

| Component | Detail |
|---|---|
| Domain | `lab.local` (single forest, single domain) |
| Domain controller | DC01 — Windows Server 2022 Standard Evaluation |
| Roles | AD DS, DNS, File and Storage Services |
| DC resources | 4 GB RAM, ~60 GB disk (VirtualBox VM) |
| DC address | 192.168.10.10/24, static, DHCP disabled |
| Network | VirtualBox internal network — no internet route, no port forwarding |
| Time | DC01 is the PDC emulator and the lab's authoritative clock (UTC+00:00, London) |

Network notes:

- All lab traffic stays on the internal network. Nothing in this lab is
  reachable from, or attacks, any outside system.
- The default gateway (192.168.10.1) is a placeholder for a future
  router VM; on the current internal-only network it provides no
  internet route, which is intentional isolation.
- `lab.local` is a common home-lab name. In production I would use a
  subdomain of a domain the organisation owns, because `.local` is
  reserved for mDNS and can cause name-resolution conflicts.

## What has been built and verified

- Promoted DC01 to a domain controller for `lab.local` with AD DS and
  AD-integrated DNS.
- Created an OU structure (Admins, Employees, Finance, HR, IT) and
  user accounts in the directory.
- Joined a Windows Pro client VM to the domain and verified a domain
  user can sign in on that separate machine — authentication is
  handled by DC01, not a local account.
- Configured a static IP address for the DC and verified it with
  `ipconfig /all`.
- Corrected the DC's time zone from UTC-08:00 to UTC+00:00 and verified
  the clock. Kerberos tolerates only about five minutes of clock skew,
  so time is checked before anything that depends on authentication.
- Confirmed the Windows Defender Firewall profile moved from Public to
  Domain once the DC was correctly recognised on its own domain.
- Verified DNS is serving Active Directory, not just running:
  - `_ldap._tcp.dc._msdcs.lab.local` SRV record resolves to
    `dc01.lab.local` on port 389.
  - The additional A record resolves `dc01.lab.local` to 192.168.10.10.
  - This is the record a client queries to locate a domain controller
    for logon.
- Ran `dcdiag` and `dcdiag /q` for domain health. Partition tests,
  VerifyReferences, LocatorCheck and Intersite passed. The only failure
  was SystemLog, caused by unexpected-shutdown events (6008 and 41)
  from a restart — log noise, not an AD failure. Full detail in
  [docs/baseline-verification.md](docs/baseline-verification.md).
- Triaged Server Manager events instead of ignoring them: activation
  errors (Security-SPP) are expected on an isolated evaluation install,
  DistributedCOM 10016 was assessed as benign, DNS 4013 warnings were
  the normal boot-time wait for AD DS initial synchronisation, and the
  Time-Service warning reflected DC01 being the forest-root PDC
  emulator with no external time source.

## Scripts

- [`scripts/Get-LabInventory.ps1`](scripts/Get-LabInventory.ps1) —
  read-only inventory of users, groups, privileged group membership,
  organisational units and computer accounts. It changes nothing and
  prints no passwords. Run it on the DC to review the directory before
  making changes.

## Screenshots

Evidence screenshots are kept in [`screenshots/`](screenshots/) with a
checklist of what each one proves. Screenshots are cropped to the
relevant window and checked for passwords or personal data before
publishing.

## Roadmap

- [x] Domain controller promoted and baseline verified
- [ ] Inventory and tidy existing users/groups (disable stale accounts,
      review Domain Admins membership)
- [x] OU structure (Admins, Employees, Finance, HR, IT)
- [ ] Security groups and least-privilege review
- [ ] Password, account-lockout and audit policy via Group Policy
- [x] Join a Windows client to the domain and verify domain logon
- [ ] Sysmon on the endpoint and log forwarding to a SIEM (Wazuh)
- [ ] Simulate a brute-force logon attack inside the isolated lab,
      detect it, and write up the incident (MITRE ATT&CK T1110)
- [ ] Test account-lockout remediation

## Security notes

- Lab only: evaluation software, isolated network, test accounts.
- No real passwords, tokens or personal data are committed to this
  repository.
- Attack simulation, when added, runs only against my own lab VMs.
