# Screenshots

Evidence for the lab, named for what each image proves. Crop to the
relevant window and check every image for passwords, tokens or
personal data before publishing.

Suggested set for the first publish:

- [ ] `01-dc01-server-manager.png` — DC01, lab.local, roles, static IP,
      Domain firewall profile, UTC+00:00
- [ ] `02-dns-online.png` — DNS role online at 192.168.10.10
- [ ] `03-ipconfig.png` — static IP, DHCP disabled, DNS servers
- [ ] `04-ldap-srv-record.png` — `_ldap._tcp.dc._msdcs.lab.local`
      resolving to dc01.lab.local:389 with A record 192.168.10.10
- [ ] `05-dcdiag-q.png` — `dcdiag /q` showing SystemLog as the only
      failure, from shutdown events
- [ ] `06-ad-users-and-computers.png` — lab.local OU structure in ADUC
      (Admins, Employees, Finance, HR, IT; check usernames are test
      accounts you are happy to publish)
- [ ] `07-domain-user-logon.png` — domain user signing in on the
      separate Windows Pro client VM
- [ ] `07b-other-user-domain-prompt.png` — the "Other user" screen
      showing "Sign in to: LAB", proving any domain account can log
      on at this machine (no password typed in the shot)
- [ ] `08-client-whoami.png` — on the client after logon: `whoami`,
      `whoami /groups` and `ipconfig /all` showing the domain account
      and DNS pointing at DC01

Add later, as phases complete: OU/group structure, Group Policy
settings, domain-joined client, Sysmon/Wazuh alerts, incident
timeline.
