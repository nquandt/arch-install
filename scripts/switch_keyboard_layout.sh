#!/usr/bin/env bash
# Toggle the US layout between basic and alt-intl.
if [[ $(hyprctl getoption input.kb_variant -j | jq -r .str) == "alt-intl" ]]; then
  next=basic
else
  next=alt-intl
fi
hyprctl eval "hl.config({ input = { kb_variant = \"$next\" } })"
