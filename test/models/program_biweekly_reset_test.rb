require "test_helper"

class ProgramBiweeklyResetTest < ActiveSupport::TestCase
  setup do
    # 基準日は月曜、放送は水曜。最初の更新日は 2026-04-22
    @program = Program.create!(name: "隔週", frequency_type: :biweekly, weekday: 3, base_date: Date.new(2026, 4, 20))
  end

  test "基準日と曜日が違っていても、更新日の当日を更新日とみなす" do
    assert_equal Date.new(2026, 4, 22), @program.current_update_date(Date.new(2026, 4, 22))
    assert @program.is_updated_today?(Date.new(2026, 4, 22))
  end

  test "更新のない週は、前回の更新日を返す" do
    assert_equal Date.new(2026, 4, 22), @program.current_update_date(Date.new(2026, 4, 29))
    assert_equal Date.new(2026, 4, 22), @program.current_update_date(Date.new(2026, 5, 5))
    assert_equal Date.new(2026, 5, 6), @program.current_update_date(Date.new(2026, 5, 6))
  end

  test "最初の更新日より前は、更新日がない" do
    assert_nil @program.current_update_date(Date.new(2026, 4, 19))
    assert_nil @program.current_update_date(Date.new(2026, 4, 21))
  end

  test "聴いた番組は、次の更新日に未聴取へ戻る" do
    @program.mark_as_listened!(Date.new(2026, 4, 22))

    Program.reset_stale_listened!(Date.new(2026, 5, 5))
    assert @program.reload.listened

    Program.reset_stale_listened!(Date.new(2026, 5, 6))
    assert_not @program.reload.listened
  end

  test "次回と今回の更新日は、いつでも14日違いになる" do
    (Date.new(2026, 4, 22)..Date.new(2026, 7, 1)).each do |date|
      assert_equal 14, (@program.next_update_date(date) - @program.current_update_date(date)).to_i, date.to_s
    end
  end
end
