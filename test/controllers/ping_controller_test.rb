require "test_helper"

class PingControllerTest < ActionDispatch::IntegrationTest
  test "ログインしていなくても200を返し、DBに問い合わせる" do
    queries = []
    subscriber = ActiveSupport::Notifications.subscribe("sql.active_record") { |*, payload| queries << payload[:sql] }
    get "/ping"

    assert_response :success
    assert_includes queries, "SELECT 1"
  ensure
    ActiveSupport::Notifications.unsubscribe(subscriber)
  end
end
