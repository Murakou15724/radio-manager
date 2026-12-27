require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  test "ログインしていないと、どの画面もログイン画面へ移る" do
    [root_url, programs_url, list_programs_url, settings_url].each do |url|
      get url
      assert_redirected_to login_url
    end
  end

  test "ログインしていないと、番組を変更できない" do
    program = Program.create!(name: "番組", frequency_type: :weekly, weekday: 1)

    assert_no_difference("Program.count") do
      post programs_url, params: { program: { name: "別の番組", frequency_type: "weekly" } }
      delete program_url(program)
    end
    patch program_url(program), params: { program: { name: "変更" } }
    patch toggle_program_url(program)

    assert_equal "番組", program.reload.name
    assert_not program.listened
  end

  test "ログアウトすると、ログイン画面へ戻る" do
    post login_url, params: { password: ENV["APP_PASSWORD"] }
    get root_url
    assert_response :success

    delete logout_url
    assert_redirected_to login_url
    get root_url
    assert_redirected_to login_url
  end
end
