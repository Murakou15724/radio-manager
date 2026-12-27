class SessionsController < ApplicationController
  MAX_ATTEMPTS = 10
  ATTEMPT_WINDOW = 10.minutes
  # 送信元ごとの試行回数。サーバーを再起動すると0に戻る
  ATTEMPTS = ActiveSupport::Cache::MemoryStore.new

  skip_before_action :require_login, only: [:new, :create]
  before_action :limit_attempts, only: :create

  def new
    redirect_to root_path if logged_in?
  end

  def create
    if app_password.nil?
      reject_login "サーバーにパスワードが設定されていません（APP_PASSWORD、#{MIN_PASSWORD_LENGTH}文字以上）", :service_unavailable
    elsif ActiveSupport::SecurityUtils.secure_compare(params[:password].to_s, app_password)
      reset_session
      session[:login] = login_stamp
      redirect_to root_path, notice: "ログインしました"
    else
      reject_login "パスワードが違います", 422
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "ログアウトしました"
  end

  private

  def limit_attempts
    count = ATTEMPTS.increment("login:#{request.remote_ip}", 1, expires_in: ATTEMPT_WINDOW)
    reject_login "試した回数が多すぎます。10分ほど待ってください", :too_many_requests if count > MAX_ATTEMPTS
  end

  def reject_login(message, status)
    @error = message
    render :new, status: status
  end
end
