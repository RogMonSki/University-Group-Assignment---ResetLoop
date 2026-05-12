# frozen_string_literal: true

require 'rspec/core/rake_task'

namespace :spec do
  desc 'Run performance/benchmark specs'
  RSpec::Core::RakeTask.new(:performance) do |t|
    t.pattern = 'spec/performance/**/*_spec.rb'
    t.rspec_opts = '--options spec/.rspec-benchmark'
  end
end
