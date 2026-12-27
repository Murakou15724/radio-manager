namespace :keep_alive do
  desc "SupabaseのDBから10分ごとに /ping を呼ぶ予約を入れる(何度実行しても1件のまま)"
  task schedule: :environment do
    url = ENV["RENDER_EXTERNAL_URL"].to_s
    next puts("keep_alive: RENDER_EXTERNAL_URL がないため、予約しません") unless url.match?(%r{\Ahttps://[a-z0-9.-]+\z})

    db = ActiveRecord::Base.connection
    db.execute("CREATE EXTENSION IF NOT EXISTS pg_cron")
    db.execute("CREATE EXTENSION IF NOT EXISTS pg_net")
    # 時刻はUTC。日本時間の8:00〜23:50にあたる(Render無料枠の月750時間に収めるため、夜は休ませる)
    db.execute(<<~SQL)
      SELECT cron.schedule('radio_manager_ping', '*/10 23,0-14 * * *', $$SELECT net.http_get(url := '#{url}/ping')$$)
    SQL
    puts "keep_alive: 予約しました"
  rescue ActiveRecord::ActiveRecordError => e
    puts "keep_alive: 予約できませんでした(デプロイは続けます): #{e.message.lines.first}"
  end
end
