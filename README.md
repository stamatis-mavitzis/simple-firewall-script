# Assignment 6 – Firewall with iptables/ip6tables

## Team
- **Team number:** 71
- **Members:**
  - Stamatios Mavitzis — AM: 2018030040
  - Christos Christou — AM: 2018030126

## Short Description
In this assignment we implemented a bash script (`firewall.sh`) that uses `iptables` and
`ip6tables` to block outgoing connections to specific IPv4, IPv6 addresses and domain
names provided in a configuration file.

## Implementation Details
The script reads domain names and IP addresses from `config.txt`.  
For each domain name, DNS resolution is performed (A and AAAA records) and firewall rules
are added to reject outgoing traffic to the resolved IP addresses.

Custom chains are created for IPv4 and IPv6 and are hooked into the `OUTPUT` chain.
The script also supports saving, loading, listing and resetting firewall rules.

## Supported Options
- `-config` : Configure firewall rules based on `config.txt`
- `-save`   : Save current IPv4/IPv6 rules to `rulesV4` and `rulesV6`
- `-load`   : Load rules from `rulesV4` and `rulesV6`
- `-list`   : List current IPv4 and IPv6 rules
- `-reset`  : Reset all rules to default (ACCEPT)
- `-help`   : Display help information

All commands must be executed with root privileges.

## Testing and Results
After running the script with the `-config` option, several advertising-related domains
fail to load or result in connection timeouts when tested using `curl` or a web browser.

However, some ad-related domains (such as `doubleclick.net`) still respond with HTTP
redirects. This behavior is expected due to the following reasons:
- Use of HTTP redirections before reaching the actual ad-serving servers
- Shared CDNs where ad services and legitimate services use the same IP addresses
- Frequently changing IP addresses for advertising infrastructure
- Ads served from first-party domains or cached content

Therefore, while many ads are blocked, some advertisements may still persist.

## Conclusion
The firewall script successfully demonstrates how `iptables` and `ip6tables` can be used
to block traffic to specific domains and IP addresses. The limitations observed are inherent
to static IP-based blocking mechanisms.
