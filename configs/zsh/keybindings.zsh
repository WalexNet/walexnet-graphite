# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite
bindkey -v
for graphite_map in viins vicmd; do
    bindkey -M "$graphite_map" '^[[3~' delete-char
    bindkey -M "$graphite_map" '^[[2~' overwrite-mode
    for graphite_key in '^[[H' '^[OH' '^[[1~'; do
        bindkey -M "$graphite_map" "$graphite_key" beginning-of-line
    done
    for graphite_key in '^[[F' '^[OF' '^[[4~'; do
        bindkey -M "$graphite_map" "$graphite_key" end-of-line
    done
done
unset graphite_map graphite_key
