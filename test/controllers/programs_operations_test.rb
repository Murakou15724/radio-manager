require "test_helper"

class ProgramsOperationsTest < ActionDispatch::IntegrationTest
  setup do
    post login_url, params: { password: ENV["APP_PASSWORD"] }
    @program = Program.create!(name: "深夜の番組", frequency_type: :weekly, weekday: Date.current.wday, listened: false)
  end

  test "番組を登録すると、未聴取としてメイン画面に出る" do
    assert_difference("Program.count", 1) do
      post programs_url, params: { program: { name: "朝の番組", frequency_type: "weekly", weekday: 1 } }
    end
    assert_redirected_to root_url
    assert_not Program.find_by!(name: "朝の番組").listened

    follow_redirect!
    assert_select ".program-section .program-card-name", "朝の番組"
  end

  test "編集画面で今の内容を表示し、更新できる" do
    get edit_program_url(@program)
    assert_response :success
    assert_select "#program_name[value='深夜の番組']"

    patch program_url(@program), params: { program: { name: "新しい名前", weekday: 5 } }
    assert_response :redirect
    assert_equal ["新しい名前", 5], @program.reload.values_at(:name, :weekday)
  end

  test "番組を削除できる" do
    assert_difference("Program.count", -1) { delete program_url(@program) }
    assert_response :redirect
  end

  test "聴いたと未聴取を切り替えられる" do
    patch toggle_program_url(@program)
    assert_redirected_to root_url
    assert @program.reload.listened
    assert_equal Date.current, @program.last_checked_date

    patch toggle_program_url(@program)
    assert_not @program.reload.listened
  end

  test "更新日を過ぎた番組は、メイン画面を開くと未聴取に戻る" do
    @program.update!(listened: true, last_checked_date: Date.current - 7)
    get root_url
    assert_not @program.reload.listened
  end

  test "番組一覧と設定を表示できる" do
    get list_programs_url
    assert_response :success
    assert_select ".program-card-name", "深夜の番組"

    get settings_url
    assert_response :success
    assert_select "form[action='#{logout_path}']"
  end
end
