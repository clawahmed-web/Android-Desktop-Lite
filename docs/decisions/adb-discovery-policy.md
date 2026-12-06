# ADB discovery policy (Patch 016)

Patch 016 validates a user-selected ADB guest endpoint as policy data. The caller must provide an explicit `userSelected=true` selection with schema version 1 and a numeric IP-literal endpoint. Only IPv4 or IPv6 loopback addresses are accepted. Hostnames are rejected so validation never performs DNS resolution.

## Accepted format

- IPv4: `127.0.0.1:5555` or another numeric address in the IPv4 loopback range with a valid TCP port.
- IPv6: `[::1]:5555` or another numeric IPv6 loopback literal in brackets with a valid TCP port.
- Ports must be decimal integers from 1 through 65535. Wildcard, remote, non-loopback, DNS-name, malformed, unbracketed IPv6, and unselected endpoints fail with stable codes.

A successful result contains a normalized endpoint and `queryPerformed=false`, `networkAccessed=false`. The validator does not prove that the endpoint exists, belongs to Android, or is safe to contact. The caller must obtain `userSelected` only after an explicit user action; the boolean is not an authentication mechanism.

## Scope boundary

No sockets are opened, no ADB executable is invoked. No network scan occurs in this patch. Future query code must use only the validated, explicitly selected endpoint and must never enumerate the host or LAN to discover targets automatically.

`tests/AdbDiscovery.Tests.ps1` uses only fixed string fixtures and offline IP-literal parsing. It checks both loopback families, selection requirements, stable rejection codes, and the no-process/no-network source boundary.
