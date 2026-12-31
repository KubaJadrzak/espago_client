# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ClientAuthorizeTest < Minitest::Test
  #: -> void
  def test_posts_without_a_body_and_reads_the_authorization_result
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/clients/cli_a34b-PyzXW01cV-D/authorize')
      .to_return(status: 201, body: File.read('test/fixtures/client_authorize_failed.json'))

    request = EspagoClient::Request::Client::Authorize.new(env:, client_id: 'cli_a34b-PyzXW01cV-D')
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, 'https://sandbox.espago.com/api/clients/cli_a34b-PyzXW01cV-D/authorize') { |sent| sent.body.nil? || sent.body.empty? }
    assert_instance_of EspagoClient::Response::Client, response

    client = response.body #: as !nil
    card = client.card #: as !nil

    refute_nil card.authorized
    refute card.authorized
    assert_equal '1A', card.issuer_response_code
  end

  #: -> void
  def test_refuses_an_empty_client_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::Authorize.new(env:, client_id: '') }
  end
end
