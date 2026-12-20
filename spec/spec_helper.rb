# frozen_string_literal: true

require "bundler/setup"
Bundler.require(:default, :test)

Dir[File.expand_path("../plugins/*/lib", __dir__)].each {|lib| $LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib) }

RSpec.configure do |config|
  config.order = :random
  config.include FactoryBot::Syntax::Methods
  config.before(:suite) { FactoryBot.find_definitions }
  config.after { FactoryBot.rewind_sequences }
  config.mock_with(:rspec) {|mocks| mocks.verify_partial_doubles = true }
end

require "simplecov"
SimpleCov.start
