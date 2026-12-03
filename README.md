# MoonBit Hands-on (devcontainer / docker compose)

MoonBit の言語仕様をローカルで触るための環境です。同じソースを **native バイナリ** と **ブラウザ（JS / Wasm-GC）** の両方で実行できます。

```
.
├── .devcontainer/
│   ├── Dockerfile          # ubuntu 24.04 + 公式インストーラで moon を導入 + Node 22 + clang
│   └── devcontainer.json   # compose.yaml を参照（定義は 1 か所に集約）
├── compose.yaml            # moonbit（開発用）/ browser（GUIブラウザ, profile=gui）
├── playground/             # MoonBit モジュール
│   ├── moon.mod
│   ├── main/               # 実行可能パッケージ（println で各機能をデモ）
│   ├── lang/               # 言語仕様サンプル + テスト（構造体/enum/trait/エラー/ジェネリクス）
│   └── webapi/             # JS・Wasm-GC 両方にエクスポートする関数
├── web/index.html          # JS と Wasm-GC の結果・速度・wasm の import/export を並べて表示
└── scripts/
    ├── mb                  # ヘルパー CLI
    ├── serve.mjs           # 依存ゼロの静的サーバ + ライブリロード
    └── setup.sh            # コンテナ作成後の初期化
```

## 起動

**A. devcontainer**: VS Code で開いて「Reopen in Container」。`setup.sh` が自動で走ります。

**B. docker compose でアタッチ**

```bash
docker compose up -d --build
docker compose exec moonbit bash
bash scripts/setup.sh        # 初回のみ
```

## 使い方

| コマンド | 内容 |
|---|---|
| `mb run` | `moon run main --target native` |
| `mb run js` / `mb run wasm-gc` | 別バックエンドで実行（js は Node で実行） |
| `mb all` | 4 バックエンドすべてで main を実行して出力を比較 |
| `mb exe` | native をリリースビルドし、**生成バイナリを直接実行**（`file` とサイズも表示） |
| `mb test` | `moon test --target all` |
| `mb serve` | js/wasm-gc をビルド → `.mbt` の変更を監視して再ビルド → `:8080` で配信 |
| `mb wat` | wasm（MVP）出力を WAT に逆アセンブルして読む |
| `mb artifacts` | ビルド成果物の一覧 |

### ブラウザで確認する方法（2 通り）

1. **ホストのブラウザ**: `mb serve` 実行後、 http://localhost:8080 を開く  
   compose が `127.0.0.1:8080` に公開しているので、外部ネットワークには出ません。
2. **コンテナ内の軽量ブラウザ**（ホスト側にブラウザを使いたくないとき）  
   `docker compose --profile gui up -d` → http://localhost:3000 にアクセスすると、Firefox の画面が WebGUI（KasmVNC）で表示されます。中で http://moonbit:8080 が開いた状態で起動します。

## 注意点

- **CPU アーキテクチャ**: MoonBit のネイティブツールチェーンは Linux では x86_64 版のみです。そのため `platform: linux/amd64` を固定しています。Apple Silicon では Rosetta（Docker Desktop の「Use Rosetta for x86/amd64 emulation」）を有効にすると速く動きます。
- **仕様変更が速い**: v0.10 系でマニフェストが `moon.mod.json` / `moon.pkg.json` から DSL 形式（`moon.mod` / `moon.pkg`）に移行し、derive も `#derive(...)` 属性になりました。`moon check` が通らない場合は、`moon fmt` を実行するか、`moon new probe` で現行の雛形と見比べてください。
- **バージョン固定**: Dockerfile は常に最新版を入れます。ハンズオンの再現性が欲しい場合は、`moonup`（MoonBit 用の rustup 的ツール）で特定バージョンを固定する方法があります。
- **UID**: devcontainer はホストの UID に自動で合わせます。compose 単体で使う Linux ホストで UID が 1000 以外の場合、bind mount 上のファイル権限がずれることがあります。
