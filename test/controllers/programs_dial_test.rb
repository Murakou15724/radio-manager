require "test_helper"

class ProgramsDialTest < ActionDispatch::IntegrationTest
  setup { post login_url, params: { password: ENV["APP_PASSWORD"] } }

  test "選局盤は、周期の日数分の目盛りと、残り日数に合う針を示す" do
    travel_to Time.zone.local(2026, 4, 22, 12) do
      Program.create!(name: "毎週", frequency_type: :weekly, weekday: 6)
      Program.create!(name: "隔週", frequency_type: :biweekly, weekday: 1, base_date: Date.new(2026, 4, 20))
      Program.create!(name: "月1", frequency_type: :monthly, weekday: 1, week_of_month: 2)
      get root_url

      # 毎週: 次は4/25で残り3日。7日のうち4日進んだ位置
      assert_dial "毎週", days: 7, position: (4 / 7.0).round(4), left: 3
      # 隔週: 次は5/4で残り12日
      assert_dial "隔週", days: 14, position: (2 / 14.0).round(4), left: 12
      # 月1: 次は5/11で残り19日
      assert_dial "月1", days: 30, position: (11 / 30.0).round(4), left: 19
    end
  end

  test "日程が未設定の番組は、針を出さない" do
    Program.create!(name: "未設定", frequency_type: :weekly)
    get root_url

    assert_select ".program-card[data-name='未設定']" do
      assert_select ".dial-needle", false
      assert_select ".days-left", "日程未設定"
    end
  end

  private

  def assert_dial(name, days:, position:, left:)
    assert_select ".program-card[data-name='#{name}']" do
      assert_select ".dial[style*='--dial-days: #{days};'][style*='--dial-position: #{position};']"
      assert_select ".days-left strong", left.to_s
    end
  end
end
