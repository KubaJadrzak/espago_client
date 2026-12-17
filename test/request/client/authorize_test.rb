# typed: true
# frozen_string_literal: true

require 'test_helper'

class ClientAuthorizeTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/clients/cli_a34b-PyzXW01cV-D/authorize".freeze

  def test_posts_without_a_body_and_reads_the_authorization_result
    stub_request(:post, URL).to_return(status: 201, body: fixture('client_authorize_failed'))

    request = EspagoClient::Request::Client::Authorize.new(env: build_env, client_id: 'cli_a34b-PyzXW01cV-D')
    client = request.call.response.body #: as !nil
    card = client.card #: as !nil

    assert_nil request.body
    assert_requested(:post, URL) { |sent| sent.body.nil? || sent.body.empty? }
    refute_nil card.authorized
    refute card.authorized
    assert_equal '1A', card.issuer_response_code
  end

  def test_refuses_an_empty_client_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::Authorize.new(env: build_env, client_id: '') }
  end
end
