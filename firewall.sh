#!/bin/bash
# You are NOT allowed to change the files' names!
config="config.txt"
rulesV4="rulesV4"
rulesV6="rulesV6"

function firewall() {
    if [ "$EUID" -ne 0 ];then
        printf "Please run as root.\n"
        exit 1
    fi
    if [ "$1" = "-config"  ]; then
        # Configure adblock rules based on domain names and IPs of $config file.

        if [ ! -f "$config" ]; then
            printf "Config file '%s' not found.\n" "$config"
            exit 1
        fi

        CHAIN_V4="ADBLOCK4"
        CHAIN_V6="ADBLOCK6"

        # Create / reset our own chains and hook them to OUTPUT
        iptables -N "$CHAIN_V4" 2>/dev/null
        iptables -F "$CHAIN_V4"
        iptables -D OUTPUT -j "$CHAIN_V4" 2>/dev/null
        iptables -I OUTPUT 1 -j "$CHAIN_V4"

        ip6tables -N "$CHAIN_V6" 2>/dev/null
        ip6tables -F "$CHAIN_V6"
        ip6tables -D OUTPUT -j "$CHAIN_V6" 2>/dev/null
        ip6tables -I OUTPUT 1 -j "$CHAIN_V6"

        # Read config lines
        while IFS= read -r line; do
            # Trim leading/trailing whitespace (basic)
            line="${line#"${line%%[![:space:]]*}"}"
            line="${line%"${line##*[![:space:]]}"}"

            # Skip empty and comments
            [ -z "$line" ] && continue
            case "$line" in
                \#*) continue ;;
            esac

            # IPv4 literal
            if echo "$line" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$'; then
                iptables -A "$CHAIN_V4" -d "$line" -j REJECT
                continue
            fi

            # IPv6 literal (simple heuristic: contains ':')
            if echo "$line" | grep -q ':'; then
                ip6tables -A "$CHAIN_V6" -d "$line" -j REJECT
                continue
            fi

            # Domain -> resolve A/AAAA and block returned IPs
            for ip in $(dig +short A "$line" 2>/dev/null | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$'); do
                iptables -A "$CHAIN_V4" -d "$ip" -j REJECT
            done

            for ip in $(dig +short AAAA "$line" 2>/dev/null | grep -E '^[0-9A-Fa-f:]+$'); do
                ip6tables -A "$CHAIN_V6" -d "$ip" -j REJECT
            done
        done < "$config"

        printf "Configured adblock rules based on '%s'.\n" "$config"

    elif [ "$1" = "-save"  ]; then
        # Save rules to $rulesV4/$rulesV6 files.

        iptables-save > "$rulesV4"
        ip6tables-save > "$rulesV6"

        printf "Saved IPv4 rules to '%s'.\n" "$rulesV4"
        printf "Saved IPv6 rules to '%s'.\n" "$rulesV6"

    elif [ "$1" = "-load"  ]; then
        # Load rules from $rulesV4/$rulesV6 files.

        if [ ! -f "$rulesV4" ]; then
            printf "Rules file '%s' not found.\n" "$rulesV4"
            exit 1
        fi
        if [ ! -f "$rulesV6" ]; then
            printf "Rules file '%s' not found.\n" "$rulesV6"
            exit 1
        fi

        iptables-restore < "$rulesV4"
        ip6tables-restore < "$rulesV6"

        printf "Loaded IPv4 rules from '%s'.\n" "$rulesV4"
        printf "Loaded IPv6 rules from '%s'.\n" "$rulesV6"

    elif [ "$1" = "-reset"  ]; then
        # Reset IPv4/IPv6 rules to default settings (i.e. accept all).

        # IPv4 reset
        iptables -F
        iptables -X
        iptables -P INPUT ACCEPT
        iptables -P OUTPUT ACCEPT
        iptables -P FORWARD ACCEPT

        # IPv6 reset
        ip6tables -F
        ip6tables -X
        ip6tables -P INPUT ACCEPT
        ip6tables -P OUTPUT ACCEPT
        ip6tables -P FORWARD ACCEPT

        printf "Reset IPv4/IPv6 rules to default ACCEPT-all.\n"

    elif [ "$1" = "-list"  ]; then
        # List IPv4/IPv6 current rules.

        printf "========== IPv4 rules ==========\n"
        iptables -L -n -v --line-numbers
        printf "\n========== IPv6 rules ==========\n"
        ip6tables -L -n -v --line-numbers
        printf "\n"

    elif [ "$1" = "-help"  ]; then
        printf "This script is responsible for creating a simple firewall mechanism. It rejects connections from specific domain names or IP addresses using iptables/ip6tables.\n\n"
        printf "Usage: $0  [OPTION]\n\n"
        printf "Options:\n\n"
        printf "  -config\t  Configure adblock rules based on the domain names and IPs of '$config' file.\n"
        printf "  -save\t\t  Save rules to '$rulesV4' and '$rulesV6'  files.\n"
        printf "  -load\t\t  Load rules from '$rulesV4' and '$rulesV6' files.\n"
        printf "  -list\t\t  List current rules for IPv4 and IPv6.\n"
        printf "  -reset\t  Reset rules to default settings (i.e. accept all).\n"
        printf "  -help\t\t  Display this help and exit.\n"
        exit 0
    else
        printf "Wrong argument. Exiting...\n"
        exit 1
    fi
}

firewall $1
exit 0
