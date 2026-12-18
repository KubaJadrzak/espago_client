# typed: true
# frozen_string_literal: true

require 'test_helper'

class ClientCheckCardTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/clients/cli_a34b-PyzXW01cV-D/check_type".freeze
  ACCESS_DENIED = <<~JSON.chomp
    {"errors":[{"code":"access:denied","message":"Access you don't have sufficient rights to access this resource","param":"access","type":"invalid_request_error"}]}
  JSON

  def test_posts_without_a_body
    stub_request(:post, URL).to_return(status: 200, body: fixture('client'))

    request = EspagoClient::Request::Client::CheckCard.new(env: build_env, client_id: 'cli_a34b-PyzXW01cV-D')
    client = request.call.response.body #: as !nil

    assert_nil request.body
    assert_requested :post, URL
    assert_equal 'cli_a34b-PyzXW01cV-D', client.id
  end

  def test_an_account_without_card_type_checks_is_denied
    stub_request(:post, URL).to_return(status: 403, body: ACCESS_DENIED)

    response = EspagoClient::Request::Client::CheckCard.new(env: build_env, client_id: 'cli_a34b-PyzXW01cV-D').call.response

    assert_predicate response, :request_failed?
    assert_equal ['access:denied'], response.api_errors.map(&:code)
  end

  def test_refuses_an_empty_client_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::CheckCard.new(env: build_env, client_id: '') }
  end
end
