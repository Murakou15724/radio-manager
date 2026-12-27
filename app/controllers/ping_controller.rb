# 10分ごとにDB側から呼ばれる。サイトとDBの両方が、使われないまま止まるのを防ぐ。
class PingController < ActionController::Base
  def show
    ActiveRecord::Base.connection.select_value("SELECT 1")
    head :ok
  end
end
