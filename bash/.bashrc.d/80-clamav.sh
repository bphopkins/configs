# ClamAV scanning helpers.
#
# Subcommands:
#   clam update    sudo freshclam — refresh virus signatures.
#   clam home      Scan ~/ as the user; log to ~/clam-scan-home-<ts>.log.
#                  Leaves out ~/.cache, ~/Desktop/math and every .lake.
#   clam full      Sudo system scan from /; log to ~/clam-scan-full-<ts>.log.
#                  Excludes /sys, /proc, /dev, /run, /var/lib/clamav. Hours-long.
#
# Setup (one-time): sudo dnf install -y clamav clamav-freshclam

clam() {
  local cmd="$1"
  local ts
  ts="$(date +%Y%m%d-%H%M)"

  case "$cmd" in
    update)
      sudo freshclam
      ;;
    home)
      # Three kinds of tree are left out, hours of reading with nothing in them
      # this scan is for: ~/.cache (browser caches and model weights), the
      # upstream Lean clone ~/Desktop/math, and every .lake, the directory a
      # Lean project keeps Mathlib's sources and build cache in. `clam full`
      # reads them all. --exclude-dir is a regex searched for in each
      # directory's path as clamscan walks down from the argument: on a
      # fixture home these three left out exactly the four trees and read
      # .cache2, a nested .cache, mathematics/, sub/math/, lake/ and a.lake/
      # (ClamAV 1.4.6, 2026-11-20).
      clamscan -ri --detect-pua=yes \
        --exclude-dir="^$HOME/\.cache\$" \
        --exclude-dir="^$HOME/Desktop/math\$" \
        --exclude-dir='/\.lake$' \
        "$HOME" 2>&1 \
        | tee "$HOME/clam-scan-home-$ts.log"
      ;;
    full)
      sudo clamscan -ri --detect-pua=yes \
        --exclude-dir='^/sys' \
        --exclude-dir='^/proc' \
        --exclude-dir='^/dev' \
        --exclude-dir='^/run' \
        --exclude-dir='^/var/lib/clamav' \
        / 2>&1 \
        | tee "$HOME/clam-scan-full-$ts.log"
      ;;
    ""|help|-h|--help)
      cat <<'EOF'
ClamAV scanning helpers.

Usage:
  clam update    Refresh virus signatures (sudo freshclam).
  clam home      Scan ~/ as your user. Log: ~/clam-scan-home-<ts>.log.
                 Leaves out ~/.cache, ~/Desktop/math and every .lake
                 (Lean's build trees); `clam full` reads them too.
  clam full      Comprehensive sudo scan from /. Log: ~/clam-scan-full-<ts>.log.
                 Excludes virtual filesystems and the signature DB itself.
                 Expect 1-3 hours.

Setup once: sudo dnf install -y clamav clamav-freshclam
Run `clam update` before scanning if signatures may be stale.
EOF
      ;;
    *)
      echo "clam: unknown subcommand '$cmd' (try 'clam help')" >&2
      return 1
      ;;
  esac
}
