require "test_helper"

class ProgramsFilterTest < ActionDispatch::IntegrationTest
  test "未聴取と聴取済みの両方の番組が、絞り込みの対象になる" do
    post login_url, params: { password: ENV["APP_PASSWORD"] }
    Program.create!(name: "未聴取の番組", frequency_type: :weekly, weekday: 1, listened: false)
    Program.create!(name: "聴いた番組", frequency_type: :weekly, weekday: 1).mark_as_listened!
    get root_url

    assert_select "[data-controller=filter]" do
      assert_select "section[data-filter-target=group] [data-filter-target=card][data-name='未聴取の番組']"
      assert_select "details[data-filter-target=group] [data-filter-target=card][data-name='聴いた番組']"
      assert_select "[data-filter-target=group] [data-filter-target=count]", 2
      assert_select "[data-filter-target=group] [data-filter-target=empty]", 2
    end
  end
end
