# typed: true
# frozen_string_literal: true

require 'test_helper'

class TokenCheckCardTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/tokens/cc_a341MGIBeIsycJLBI/check_type".freeze

  def test_posts_without_a_body_and_parses_the_token
    stub_request(:post, URL).to_return(status: 200, body: fixture('token'))

    request = EspagoClient::Request::Token::CheckCard.new(env: build_env, token_id: 'cc_a341MGIBeIsycJLBI')
    token = request.call.response.body #: as !nil

    assert_nil request.body
    assert_requested :post, URL
    assert_equal 'cc_a341MGIBeIsycJLBI', token.id
    refute token.used
    assert_equal '0006', token.card&.last4
  end

  def test_an_account_without_card_type_checks_is_denied
    raw_body = '{"errors":[{"code":"access:denied","message":"Access denied","param":"access","type":"invalid_request_error"}]}'
    stub_request(:post, URL).to_return(status: 403, body: raw_body)

    response = EspagoClient::Request::Token::CheckCard.new(env: build_env, token_id: 'cc_a341MGIBeIsycJLBI').call.response

    assert_equal ['access:denied'], response.api_errors.map(&:code)
  end

  def test_refuses_an_empty_token_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Token::CheckCard.new(env: build_env, token_id: '') }
  end
end
