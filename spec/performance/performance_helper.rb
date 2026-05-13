# frozen_string_literal: true

require 'rails_helper'
require 'rspec/benchmark'

RSpec::Matchers.define :exceed_query_count do |expected|
  query_count = nil

  match do |actual|
    queries = []
    callback = lambda { |_name, _start, _finish, _id, payload|
      queries << payload[:sql] unless payload[:name].in?(%w[SCHEMA TRANSACTION CACHE])
    }
    ActiveSupport::Notifications.subscribed(callback, 'sql.active_record') do
      actual.call
    end
    query_count = queries.size
    query_count > expected
  end

  supports_block_expectations

  failure_message do
    "expected block to execute more than #{expected} queries, but executed #{query_count}"
  end

  failure_message_when_negated do
    "expected block to not execute more than #{expected} queries, but executed #{query_count}"
  end
end

RSpec::Benchmark.configure do |config|
  config.samples = 10
end

RSpec.configure do |config|
  config.include RSpec::Benchmark::Matchers

  config.around(:each, :benchmark) do |example|
    GC.disable
    example.run
  ensure
    GC.enable
  end
end
