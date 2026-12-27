require "test_helper"

class ProgramsDisplayTest < ActionDispatch::IntegrationTest
  setup { post login_url, params: { password: ENV["APP_PASSWORD"] } }

  test "月1の月曜の番組は、曜日の札に「月曜」と出る" do
    Program.create!(name: "月1の番組", frequency_type: :monthly, weekday: 1, week_of_month: 2)
    get root_url

    assert_select ".program-card[data-name='月1の番組'] .tag", "月曜"
    assert_select ".program-card[data-name='月1の番組'] .tag", text: "毎月", count: 0
  end

  test "毎週の番組は、第何週が送られても保存しない" do
    post programs_url, params: { program: { name: "毎週の番組", frequency_type: "weekly", weekday: 2, week_of_month: 1 } }
    assert_nil Program.find_by!(name: "毎週の番組").week_of_month

    post programs_url, params: { program: { name: "月1の番組", frequency_type: "monthly", weekday: 2, week_of_month: 1 } }
    assert_equal 1, Program.find_by!(name: "月1の番組").week_of_month
  end

  test "保存済みの毎週の番組に第何週や基準日が残っていても、一覧に出さない" do
    program = Program.create!(name: "以前の番組", frequency_type: :weekly, weekday: 2)
    program.update_columns(week_of_month: 1, base_date: Date.new(2026, 4, 20))
    get list_programs_url

    assert_select ".program-card[data-name='以前の番組'] .detail-label", text: "第何週", count: 0
    assert_select ".program-card[data-name='以前の番組'] .detail-label", text: "基準日", count: 0
  end

  test "更新すると、番組一覧へ戻る" do
    program = Program.create!(name: "番組", frequency_type: :weekly, weekday: 2)
    patch program_url(program), params: { program: { name: "新しい名前" } }
    assert_redirected_to list_programs_url

    get edit_program_url(program)
    assert_select ".page-back-link a[href='#{list_programs_path}']"
  end
end
