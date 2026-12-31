# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ClientCheckCardTest < Minitest::Test
  #: -> void
  def test_posts_without_a_body
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/clients/cli_a34b-PyzXW01cV-D/check_type')
      .to_return(status: 200, body: File.read('test/fixtures/client.json'))

    request = EspagoClient::Request::Client::CheckCard.new(env:, client_id: 'cli_a34b-PyzXW01cV-D')
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, 'https://sandbox.espago.com/api/clients/cli_a34b-PyzXW01cV-D/check_type') { |sent| sent.body.nil? || sent.body.empty? }
    assert_instance_of EspagoClient::Request::Client::CheckCard::Response, response

    client = response.body #: as !nil

    assert_equal 'cli_a34b-PyzXW01cV-D', client.id
  end

  #: -> void
  def test_an_account_without_card_type_checks_is_denied
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    raw_body = %({"errors":[{"code":"access:denied","message":"Access you don't have sufficient rights to access this resource","param":"access","type":"invalid_request_error"}]})
    stub_request(:post, 'https://sandbox.espago.com/api/clients/cli_a34b-PyzXW01cV-D/check_type').to_return(status: 403, body: raw_body)

    response = EspagoClient::Request::Client::CheckCard.new(env:, client_id: 'cli_a34b-PyzXW01cV-D').call.response

    assert_predicate response, :request_failed?
    assert_equal ['access:denied'], response.api_errors.map(&:code)
  end

  #: -> void
  def test_refuses_an_empty_client_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::CheckCard.new(env:, client_id: '') }
  end
end
