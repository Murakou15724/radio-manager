require "test_helper"
require "minitest/mock"
require "rake"

class KeepAliveTest < ActiveSupport::TestCase
  # 実行されたSQLを記録するだけの、DB接続の代わり
  class FakeConnection
    attr_reader :statements

    def initialize(error: nil)
      @error = error
      @statements = []
    end

    def execute(sql)
      raise @error if @error

      @statements << sql
    end
  end

  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("keep_alive:schedule")
    @original_url = ENV["RENDER_EXTERNAL_URL"]
  end

  teardown { ENV["RENDER_EXTERNAL_URL"] = @original_url }

  test "RENDER_EXTERNAL_URLの/pingを、日本時間8:00〜23:50に10分ごとに呼ぶ予約を入れる" do
    db = FakeConnection.new
    output = run_task("https://example.onrender.com", db)

    assert_match "予約しました", output
    assert_equal 3, db.statements.size
    assert_includes db.statements.last, "'radio_manager_ping', '*/10 23,0-14 * * *'"
    assert_includes db.statements.last, "url := 'https://example.onrender.com/ping'"
  end

  test "URLがない、または形が正しくないときは、DBに触れない" do
    [nil, "http://example.com", "https://example.com/'; DROP TABLE programs; --"].each do |url|
      db = FakeConnection.new
      assert_match "予約しません", run_task(url, db)
      assert_empty db.statements
    end
  end

  test "予約に失敗しても、例外を出さずデプロイを続ける" do
    db = FakeConnection.new(error: ActiveRecord::StatementInvalid.new("pg_cron is not available"))
    assert_match "予約できませんでした", run_task("https://example.onrender.com", db)
  end

  private

  def run_task(url, connection)
    ENV["RENDER_EXTERNAL_URL"] = url
    output, = capture_io do
      ActiveRecord::Base.stub(:connection, connection) { Rake::Task["keep_alive:schedule"].execute }
    end
    output
  end
end
