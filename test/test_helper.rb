ENV["RAILS_ENV"] ||= "test"
ENV["APP_PASSWORD"] = "test-password-123"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # ログインの試行回数を、テストごとに0に戻す
    setup { SessionsController::ATTEMPTS.clear }

    # Add more helper methods to be used by all tests here...
  end
end
