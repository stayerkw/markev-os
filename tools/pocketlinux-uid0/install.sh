#!/bin/sh
# Run Claude Code on PocketLinux v1.0.717+ where sudo no longer gives uid 0.
# Installs a tiny LD_PRELOAD shim + a "claude-pl" launcher, and points the
# "claude" alias in ~/.bashrc to it. Backs up ~/.bashrc first. Undo:
#   cp ~/.bashrc.before-uid0 ~/.bashrc
set -e
BASE=https://raw.githubusercontent.com/stayerkw/markev-os/main/tools/pocketlinux-uid0
mkdir -p "$HOME/.local/lib" "$HOME/.local/bin" "$HOME/.claude-tmp"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL -o "$HOME/.local/lib/libuid0.so" "$BASE/libuid0-arm64.so"
else
  python3 -c "import urllib.request,sys;urllib.request.urlretrieve(sys.argv[1],sys.argv[2])" \
    "$BASE/libuid0-arm64.so" "$HOME/.local/lib/libuid0.so"
fi
cat > "$HOME/.local/bin/claude-pl" <<'EOS'
#!/bin/sh
export CLAUDE_CODE_TMPDIR="$HOME/.claude-tmp"
if [ "$(id -u)" = "0" ]; then exec "$HOME/.local/bin/claude" "$@"; fi
LD_PRELOAD="$HOME/.local/lib/libuid0.so${LD_PRELOAD:+:$LD_PRELOAD}" exec "$HOME/.local/bin/claude" "$@"
EOS
chmod +x "$HOME/.local/bin/claude-pl"
[ -f "$HOME/.bashrc.before-uid0" ] || cp "$HOME/.bashrc" "$HOME/.bashrc.before-uid0"
grep -v "^alias claude=" "$HOME/.bashrc.before-uid0" > "$HOME/.bashrc.new"
echo "alias claude='$HOME/.local/bin/claude-pl'" >> "$HOME/.bashrc.new"
mv "$HOME/.bashrc.new" "$HOME/.bashrc"
echo "OK. Now run:  $HOME/.local/bin/claude-pl -c"
