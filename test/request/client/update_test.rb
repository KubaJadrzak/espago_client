# typed: true
# frozen_string_literal: true

require 'test_helper'

class ClientUpdateTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/clients/cli_a34b-PyzXW01cV-D".freeze

  def test_puts_the_changed_fields_and_parses_the_client
    stub_request(:put, URL).to_return(status: 200, body: fixture('client'))

    request = EspagoClient::Request::Client::Update.new(env: build_env, client_id: 'cli_a34b-PyzXW01cV-D') { |b| b.description = 'probe client 1797545311' }
    client = request.call.response.body #: as !nil

    assert_requested :put, URL, body: '{"description":"probe client 1797545311"}'
    assert_equal 'probe client 1797545311', client.description
  end

  def test_refuses_an_empty_client_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::Update.new(env: build_env, client_id: '') { |b| b.email = 'a@example.com' } }
  end
end
