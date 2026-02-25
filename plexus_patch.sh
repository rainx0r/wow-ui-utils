#!/usr/bin/env bash
set -euo pipefail

file="${1:-Layout.lua}"

if [[ ! -f "$file" ]]; then
  echo "Error: file not found: $file" >&2
  exit 1
fi

# Idempotent: skip if patch already exists in PostEnable().
if perl -0777 -ne '
  if ( /function\s+PlexusLayout:PostEnable\(\)(.*?)^\s*end\b/ms ) {
    exit( ($1 =~ /self\.frame:SetScale\(self\.db\.profile\.scale\)/) ? 0 : 1 );
  }
  exit 2;
' "$file"; then
  echo "Patch already present in $file"
  exit 0
fi

# Replace self:Scale() right after self:RestorePosition() in PostEnable().
perl -0777 -i -pe '
  our $count = 0;
  $count += s{(function\s+PlexusLayout:PostEnable\(\).*?self:RestorePosition\(\))(\R)([ \t]*)self:Scale\(\)}{$1$2$3-- HACK:$2$3self.frame:SetScale(self.db.profile.scale)$2$3-- self:Scale()}s;
  END {
    die "Could not find self:Scale() after self:RestorePosition() in PostEnable()\n" if !$count;
  }
' "$file"

echo "Patch applied to $file"
