# typed: strict
# frozen_string_literal: true

require 'espago_client'
require 'minitest/autorun'
require 'vcr'
require 'webmock/minitest'

VCR.configure do |config|
  config.cassette_library_dir = File.expand_path('cassettes', __dir__)
  config.hook_into :webmock
  config.filter_sensitive_data('<ESPAGO_APP_ID>') { ENV.fetch('ESPAGO_APP_ID', nil) }
  config.filter_sensitive_data('<ESPAGO_PASSWORD>') { ENV.fetch('ESPAGO_PASSWORD', nil) }
  config.filter_sensitive_data('<ESPAGO_AUTHORIZATION>') do |interaction|
    interaction.request.headers['Authorization']&.first
  end
end
