require "test_helper"

# Transaction pooler で必要な設定が、外れていないことを確かめる
class ProductionDatabaseTest < ActiveSupport::TestCase
  test "本番のDB接続では、prepared statement と advisory lock を使わない" do
    yaml = ERB.new(Rails.root.join("config/database.yml").read).result
    production = YAML.safe_load(yaml, aliases: true).fetch("production")

    assert_equal false, production["prepared_statements"]
    assert_equal false, production["advisory_locks"]
  end
end
