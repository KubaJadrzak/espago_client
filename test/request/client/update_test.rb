# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ClientUpdateTest < Minitest::Test
  #: -> void
  def test_puts_the_changed_fields_and_parses_the_client
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:put, 'https://sandbox.espago.com/api/clients/cli_a34b-PyzXW01cV-D').to_return(status: 200, body: File.read('test/fixtures/client.json'))

    request = EspagoClient::Request::Client::Update.new(env:, client_id: 'cli_a34b-PyzXW01cV-D') { |b| b.description = 'probe client 1797545311' }
    response = request.call.response

    assert_requested :put, 'https://sandbox.espago.com/api/clients/cli_a34b-PyzXW01cV-D', body: '{"description":"probe client 1797545311"}'
    assert_instance_of EspagoClient::Request::Client::Update::Response, response

    client = response.body #: as !nil

    assert_equal 'probe client 1797545311', client.description
  end

  #: -> void
  def test_refuses_an_empty_client_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::Update.new(env:, client_id: '') { |b| b.email = 'a@example.com' } }
  end
end
