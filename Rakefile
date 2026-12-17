# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'minitest/test_task'
require 'rubocop/rake_task'

Minitest::TestTask.create
RuboCop::RakeTask.new

task :sorbet do
  sh 'bundle exec srb tc'
end

task default: %i[rubocop sorbet test]

task :rbi do
  sh 'bundle exec tapioca dsl --outdir=rbi'
end
