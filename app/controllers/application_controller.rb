class ApplicationController < ActionController::Base
  MIN_PASSWORD_LENGTH = 12

  before_action :require_login
  helper_method :logged_in?

  private

  # 未設定または短すぎるときは nil を返し、誰もログインできないようにする
  def app_password
    value = ENV["APP_PASSWORD"].to_s
    value if value.length >= MIN_PASSWORD_LENGTH
  end

  # パスワードから作る印。パスワードを変えると、以前のログインはすべて無効になる
  def login_stamp
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, "login:#{app_password}")
  end

  def logged_in?
    app_password.present? && ActiveSupport::SecurityUtils.secure_compare(session[:login].to_s, login_stamp)
  end

  def require_login
    unless logged_in?
      redirect_to login_path
    end
  end
end
