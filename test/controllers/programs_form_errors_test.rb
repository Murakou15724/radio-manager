require "test_helper"

class ProgramsFormErrorsTest < ActionDispatch::IntegrationTest
  setup do
    post login_url, params: { password: ENV["APP_PASSWORD"] }
    Program.create!(name: "未聴取の番組", frequency_type: :weekly, weekday: 1, listened: false)
    @listened = Program.create!(name: "聴いた番組", frequency_type: :weekly, weekday: 1)
    @listened.mark_as_listened!
  end

  test "番組名が空で登録すると、理由と入力内容、番組の一覧を表示する" do
    assert_no_difference("Program.count") do
      post programs_url, params: { program: { name: "", frequency_type: "weekly", weekday: 3 } }
    end

    assert_response 422
    assert_select ".form-errors li", "番組名を入力してください"
    assert_select ".quick-add-panel.is-open"
    assert_select "#program_weekday option[selected][value='3']"
    assert_select ".program-card-name", "未聴取の番組"
    assert_select ".program-card-name", "聴いた番組"
  end

  test "番組名を空にして更新すると、理由と入力内容を表示し、保存しない" do
    patch program_url(@listened), params: { program: { name: "", weekday: 5 } }

    assert_response 422
    assert_select ".form-errors li", "番組名を入力してください"
    assert_select "#program_weekday option[selected][value='5']"
    assert_equal "聴いた番組", @listened.reload.name
  end

  test "選択肢にない頻度や範囲外の値は、500ではなく入力エラーになる" do
    post programs_url, params: { program: { name: "番組", frequency_type: "bogus" } }
    assert_response 422
    assert_select ".form-errors li", "頻度を選んでください"

    post programs_url, params: { program: { name: "番組", frequency_type: "monthly", week_of_month: 9 } }
    assert_response 422
    assert_select ".form-errors li", "第何週は1〜5で入力してください"
  end

  test "エラーがないときは、エラー欄を出さず、登録欄も閉じている" do
    get root_url
    assert_select ".form-errors", false
    assert_select ".quick-add-panel.is-open", false
  end
end
