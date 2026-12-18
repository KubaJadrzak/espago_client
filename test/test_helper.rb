# typed: true
# frozen_string_literal: true

require 'espago_client'
require 'minitest/autorun'
require 'vcr'
require 'webmock/minitest'

module TestSupport
  BASE_URL = 'https://sandbox.espago.com'
  FIXTURES_DIR = File.expand_path('fixtures', __dir__)

  def build_env
    EspagoClient::Env.new(base_url: BASE_URL, app_id: 'ms_app', password: 'secret')
  end

  def build_result(status: nil, body: nil, error: nil)
    EspagoClient::Connection::Result.new(status:, body:, error:)
  end

  def true_predicates(subject, names)
    names.select { |name| subject.public_send(name) }
  end

  def fixture(name)
    File.read(File.join(FIXTURES_DIR, "#{name}.json"))
  end
end

VCR.configure do |config|
  config.cassette_library_dir = File.expand_path('cassettes', __dir__)
  config.hook_into :webmock
  config.filter_sensitive_data('<ESPAGO_APP_ID>') { ENV.fetch('ESPAGO_APP_ID', nil) }
  config.filter_sensitive_data('<ESPAGO_PASSWORD>') { ENV.fetch('ESPAGO_PASSWORD', nil) }
  config.filter_sensitive_data('<ESPAGO_AUTHORIZATION>') do |interaction|
    interaction.request.headers['Authorization']&.first
  end
end
