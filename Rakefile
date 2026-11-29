# frozen_string_literal: true

require 'rake/testtask'
require 'rubocop/rake_task'

Rake::TestTask.new(:test) do |t|
  t.libs << 'lib' << 'test'
  t.test_files = FileList['test/**/*_test.rb']
  t.warning = true
end

RuboCop::RakeTask.new(:rubocop)

desc 'Type-check lib/ against the RBS signatures with Steep'
task :steep do
  sh 'bundle', 'exec', 'steep', 'check'
end

desc 'Run all checks: tests, style and types'
task check: %i[test rubocop steep]

task default: :check
