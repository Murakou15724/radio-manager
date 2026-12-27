require "test_helper"

class ProgramsDestroyTest < ActionDispatch::IntegrationTest
  setup do
    post login_url, params: { password: ENV["APP_PASSWORD"] }
    @program = Program.create!(name: "削除する番組", frequency_type: :weekly, weekday: 1)
  end

  test "編集画面から削除しても、番組一覧が表示される" do
    assert_difference("Program.count", -1) do
      delete program_url(@program), headers: { "Referer" => edit_program_url(@program) }
    end

    assert_redirected_to list_programs_url
    follow_redirect!
    assert_response :success
  end

  test "一覧と編集画面の削除ボタンは、押すと確認を出す" do
    [list_programs_url, edit_program_url(@program)].each do |url|
      get url
      assert_select "form[action='#{program_path(@program)}'][data-turbo-confirm]" do
        assert_select "input[name=_method][value=delete]"
      end
    end
  end
end
