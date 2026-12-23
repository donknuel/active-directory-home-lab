# DC01 baseline verification — 23 December 2026

Health checks run on DC01 after returning to the lab, before making
further changes. The domain and its first user accounts were created
earlier in 2026; this session verified the baseline rather than
assuming it was still healthy.

## Configuration observed

- Computer name DC01, domain `lab.local`
- Windows Server 2022 Standard Evaluation, 4 GB RAM, ~60 GB disk
- Roles: AD DS, DNS, File and Storage Services
- Static IPv4 192.168.10.10/24, DHCP disabled, gateway 192.168.10.1
  (placeholder; internal network only, no internet route)
- DNS client initially loopback only (`::1`, `127.0.0.1`) — the
  promotion default. For a single DC, pointing only at itself is
  tolerable, but setting preferred DNS to the DC's static address
  with loopback as alternate is cleaner and avoids boot-time delays.

## Issues found and fixed

1. **Time zone and clock.** DC01 showed UTC-08:00 with its clock behind
   London time. As PDC emulator it is the lab's authoritative time
   source, and Kerberos fails with more than about five minutes of
   skew. Corrected to UTC+00:00 (London) and verified after restart.
   The correction left some future-dated events in the logs; they were
   left in place and documented rather than deleting evidence.
2. **Firewall profile.** Initially Public; after the time/network
   correction it showed Domain: On, as expected for a DC on its own
   domain.

## Event triage

| Event | Assessment |
|---|---|
| Security-SPP 8198 / 1014 / 8200 | Windows activation failures. Expected on an isolated evaluation install with no route to activation/KMS. No activators or KMS hacks used. |
| DistributedCOM 10016 | Benign in this context. DCOM permissions/registry not edited just to silence it. |
| Time-Service 12 | DC01 is the forest-root PDC emulator with no domain time source above it. On an isolated network it is the authoritative clock, so all lab VMs must match it. |
| DNS 4013 | DNS waiting for AD DS initial synchronisation at boot. Short-lived on a single DC; only a problem if it repeats and DNS never answers. |
| 6008 / 41 | Unexpected shutdown / Kernel-Power from the restart. These caused the dcdiag SystemLog failure. |

## DNS verification

- Server Manager showed DNS Online at 192.168.10.10.
- `Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.lab.local` returned
  `dc01.lab.local`, priority 0, weight 100, port 389.
- The additional A record returned 192.168.10.10.

That proves clients can discover the DC for LDAP/logon, which is the
test that matters — not merely that the DNS service is running.

## dcdiag

Passed: VerifyReferences; CheckSDRefDom and CrossRefValidation for
ForestDnsZones, DomainDnsZones, Schema, Configuration and the domain
partition; LocatorCheck and Intersite for `lab.local`.

`dcdiag /q` (failures only) returned a single failure: SystemLog,
caused by the 6008/41 shutdown events above. No AD replication,
advertising or locator failures.

## Next

- Snapshot the VM as the verified baseline before further changes.
- Inventory existing users, groups, OUs and computers; review Domain
  Admins membership and password-never-expires accounts.
- Then OU/group structure, Group Policy, client join and monitoring.
