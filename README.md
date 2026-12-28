# Radio Manager

ラジオ番組の更新周期(毎週・隔週・月1回)を登録し、「未聴取」「聴取済み」を管理する小規模な Web アプリケーションです。

詳しい仕様は [`docs/application-overview.md`](docs/application-overview.md) を参照してください。

## 必要な環境

- Ruby 3.4.13（`.ruby-version` 参照）
- Bundler
- SQLite3（development / test）
- PostgreSQL（production。`docker-compose.yml` を使う場合は不要）

## セットアップ

```bash
bundle install
bin/rails db:prepare
```

## 起動

ログイン用のパスワードを `.env` に書きます（12文字以上。`.env` はGitの対象外です）。

```
APP_PASSWORD=好きなパスワード
```

```bash
bin/rails server
```

`http://localhost:3000` にアクセスすると、ログイン画面が表示されます。

## テスト

```bash
bin/rails test
```

PRを作ったときと `main` に変更が入ったときは、GitHub Actions の `Test` が同じテストを自動で実行します。

## Docker で起動する場合

```bash
docker compose up
```

`docker-compose.yml` は PostgreSQL コンテナと Web コンテナを起動します。production 用の credentials 復号鍵（`RAILS_MASTER_KEY` など）は別途環境変数等で注入する必要があります。

## 主な環境変数

| 変数 | 用途 |
|---|---|
| `APP_PASSWORD` | ログイン用のパスワード。12文字以上。未設定または短いと、誰もログインできない。変えると、ログイン中の端末もすべてログアウトになる |
| `DATABASE_URL` | production の DB 接続先 |
| `RAILS_MASTER_KEY` | production で credentials を復号するための鍵 |
| `REDIS_URL` | Action Cable（production）用。現状 Redis gem は未導入で未使用 |

その他の環境変数や運用上の注意点は [`docs/application-overview.md`](docs/application-overview.md) の「環境変数、起動、デプロイ」を参照してください。

## 停止防止

デプロイ時に `bin/render-build.sh` が `keep_alive:schedule` を実行し、DB（Supabase の pg_cron）に予約 `radio_manager_ping` を入れます。毎日 **日本時間8:00〜23:50に10分ごと** に、認証不要の `/ping` を呼び、サイトとDBの両方を起こしておきます。

- アクセス先は、Render が自動で設定する `RENDER_EXTERNAL_URL` から決まります。手元の環境では設定されていないため、予約は入りません。
- 予約に失敗しても、デプロイは続きます。デプロイログの `keep_alive:` の行で結果を確認できます。
- Render 無料枠の稼働時間は、同じワークスペースの全サービス合計で月750時間です。このアプリだけで月に約500時間使うため、同じワークスペースに常時起こしているサービスを増やすときは注意してください。

動いているかどうかは、Supabase の SQL Editor で確認できます。

```sql
SELECT status, start_time FROM cron.job_run_details
WHERE jobid = (SELECT jobid FROM cron.job WHERE jobname = 'radio_manager_ping')
ORDER BY start_time DESC LIMIT 5;
```

止めるときは、`SELECT cron.unschedule('radio_manager_ping');` を実行し、`bin/render-build.sh` から `keep_alive:schedule` を外します。
