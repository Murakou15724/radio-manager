require "test_helper"

# 本番は、ビルドで作られた一覧(マニフェスト)を起動時に読む。読めないとデプロイが失敗する。
class AssetManifestTest < ActiveSupport::TestCase
  test "ビルドで作られたアセットの一覧を読み込める" do
    Dir.mktmpdir do |dir|
      path = File.join(dir, ".sprockets-manifest-#{'0' * 32}.json")
      File.write(path, { files: {}, assets: { "application.css" => "application-1.css" } }.to_json)

      assert_equal "application-1.css", Sprockets::Manifest.new(nil, dir, path).assets["application.css"]
    end
  end
end
