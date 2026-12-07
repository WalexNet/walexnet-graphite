#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - Networking module

module_networking_required() {
    printf '%s\n' \
        ssh-client \
        iproute \
        dns-tools
}

module_networking_optional() {
    printf '%s\n' \
        iperf3 \
        tcpdump \
        nmap \
        traceroute \
        whois \
        mtr \
        ethtool
}
