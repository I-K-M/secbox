#!/bin/sh
set -eu

tools="nmap nc socat dig whois ping ip tcpdump tshark masscan traceroute openvpn sqlmap nikto whatweb hydra john hashcat yara exiftool binwalk openssl ffuf gobuster httpx nuclei python3 pipx jq rg curl git strings objdump readelf nm gdb strace ltrace xxd fls mmls icat vol volshell smbclient ldapsearch kinit ssh snmpwalk gitleaks bandit shellcheck checksec"
missing=0

for tool in $tools; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "missing: $tool" >&2
    missing=1
  fi
done

if [ "$missing" -ne 0 ]; then
  exit 1
fi

# A PATH check alone misses broken libraries and wrong-architecture binaries.
for command in \
  'nmap --version' 'tshark --version' 'hashcat --version' \
  'sqlmap --version' 'nikto -Version' 'whatweb --version' \
  'binwalk --help' 'ffuf -V' 'gobuster --version' \
  'httpx -version -duc' 'nuclei -version -duc'; do
  printf 'Checking %s\n' "$command"
  # Intentional word splitting: every command above is a trusted literal.
  # shellcheck disable=SC2086
  timeout 30 $command >/dev/null
done

# Verify the added Python analysis libraries and native CLI executables.
python3 -c 'import Evtx.Evtx, pefile, elftools, capstone, yara, scapy, impacket, ldap3'
/opt/volatility/bin/python -c 'import volatility3, pefile, yara, capstone'
for command in 'gdb --version' 'readelf --version' 'fls -V' 'smbclient --version' 'gitleaks version' 'bandit --version' 'shellcheck --version'; do
  printf 'Checking %s\n' "$command"
  # shellcheck disable=SC2086
  timeout 30 $command >/dev/null
done
timeout 60 vol --offline -h >/dev/null

echo "Secbox tool check passed."
