# ブラウザを閉じても、最後に使ってから30日間はログインしたままにする
Rails.application.config.session_store :cookie_store, key: "_radio_manager_session", expire_after: 30.days
