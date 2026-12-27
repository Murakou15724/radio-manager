require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  PASSWORD = ENV.fetch("APP_PASSWORD")

  teardown { ENV["APP_PASSWORD"] = PASSWORD }

  test "正しいパスワードだけでログインできる" do
    get login_url
    assert_select "input[type=password]"

    ["wrong-password", "", nil].each do |password|
      post login_url, params: { password: password }.compact
      assert_response 422
      assert_select ".login-error", "パスワードが違います"
      get root_url
      assert_redirected_to login_url
    end

    post login_url, params: { password: PASSWORD }
    assert_redirected_to root_url
    get root_url
    assert_response :success
  end

  test "パスワードが未設定、または短いときは、誰もログインできない" do
    [nil, "", "short"].each do |value|
      ENV["APP_PASSWORD"] = value
      post login_url, params: { password: value.to_s }
      assert_response :service_unavailable
      get root_url
      assert_redirected_to login_url
    end
  end

  test "10分間に10回を超えると、正しいパスワードでも受け付けない" do
    10.times do
      post login_url, params: { password: "wrong-password" }
      assert_response 422
    end

    post login_url, params: { password: PASSWORD }
    assert_response :too_many_requests

    travel 11.minutes do
      post login_url, params: { password: PASSWORD }
      assert_redirected_to root_url
    end
  end

  test "パスワードを変えると、以前のログインは無効になる" do
    post login_url, params: { password: PASSWORD }
    ENV["APP_PASSWORD"] = "another-password-456"
    get root_url
    assert_redirected_to login_url
  end

  test "ログインは30日間続く" do
    post login_url, params: { password: PASSWORD }
    assert_match(/_radio_manager_session=.*expires=/i, Array(response.headers["Set-Cookie"]).join("\n"))

    travel 29.days do
      get root_url
      assert_response :success
    end
  end

  test "設定画面にDBの情報を出さない" do
    post login_url, params: { password: PASSWORD }
    get settings_url
    assert_response :success
    assert_select ".db-info", false
  end

  test "停止防止とヘルスチェックは、ログインなしで使える" do
    %w[/up /ping].each do |path|
      get path
      assert_response :success
    end
  end
end
