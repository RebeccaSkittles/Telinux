#!/bin/busybox sh
# Telinux post-root tweaks — runs as uid 0 from the root shell (port 23234).
# The kernel exploit (k) mounts procfs at /incoming/proc, so the real host root
# (and its ConfigService CLI) is reachable at /incoming/proc/1/root.
HOST=/incoming/proc/1/root
if [ ! -x "$HOST/bin/ConfigService" ]; then
  echo "post: $HOST/bin/ConfigService not found (is /incoming/proc mounted?)"
  exit 2
fi
CS="busybox chroot $HOST /bin/ConfigService"

# 1) Disable the Telstra end-of-life lock/banner so the stock Roku UI comes back.
$CS -so 'fw.mvpd.eol-enabled=false' || exit 3

# 2) Software-version spoof: the About screen renders
#    "<version> <beta-text> build <build>-<platform>", so replace the beta
#    text with our own tag.
$CS -so 'fw.system.beta-text=• Telinux Jailbreak v1.0' || exit 4

# Report the effective overrides (useful for the jailbreak log).
$CS -lo
echo
printf 'eol-enabled='
$CS -gb fw.mvpd.eol-enabled=true
printf '\nbeta-text='
$CS -gs 'fw.system.beta-text= '
printf '\n'
