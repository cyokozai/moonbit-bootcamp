#!/usr/bin/env bash
# コンテナ作成後に 1 回だけ実行（devcontainer の postCreateCommand / compose では手動）
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

chmod +x "$ROOT/scripts/mb"
mkdir -p "$HOME/.local/bin"
ln -sf "$ROOT/scripts/mb" "$HOME/.local/bin/mb"
grep -q '.local/bin' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"

echo ">> toolchain"
moon version --all
node --version

echo ">> moon check"
cd "$ROOT/playground"
if ! moon check; then
  cat <<'EOF'

!! moon check が失敗しました。MoonBit は仕様変更が速いので、
   マニフェスト形式や構文が変わっている可能性があります。
   - `moon fmt` で旧構文を自動移行できる場合があります
   - `cd /tmp && moon new probe` で現行バージョンの雛形を確認してください
EOF
fi
