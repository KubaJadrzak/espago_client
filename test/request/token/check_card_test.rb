# typed: strict
# frozen_string_literal: true

require 'test_helper'

class TokenCheckCardTest < Minitest::Test
  #: -> void
  def test_posts_without_a_body_and_parses_the_token
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/tokens/cc_a341MGIBeIsycJLBI/check_type')
      .to_return(status: 200, body: File.read('test/fixtures/token.json'))

    request = EspagoClient::Request::Token::CheckCard.new(env:, token_id: 'cc_a341MGIBeIsycJLBI')
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, 'https://sandbox.espago.com/api/tokens/cc_a341MGIBeIsycJLBI/check_type') { |sent| sent.body.nil? || sent.body.empty? }
    assert_instance_of EspagoClient::Request::Token::CheckCard::Response, response

    token = response.body #: as !nil

    assert_equal 'cc_a341MGIBeIsycJLBI', token.id
    refute token.used
    assert_equal '0006', token.card&.last4
  end

  #: -> void
  def test_an_account_without_card_type_checks_is_denied
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    raw_body = '{"errors":[{"code":"access:denied","message":"Access denied","param":"access","type":"invalid_request_error"}]}'
    stub_request(:post, 'https://sandbox.espago.com/api/tokens/cc_a341MGIBeIsycJLBI/check_type').to_return(status: 403, body: raw_body)

    response = EspagoClient::Request::Token::CheckCard.new(env:, token_id: 'cc_a341MGIBeIsycJLBI').call.response

    assert_predicate response, :request_failed?
    assert_equal ['access:denied'], response.api_errors.map(&:code)
  end

  #: -> void
  def test_refuses_an_empty_token_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Token::CheckCard.new(env:, token_id: '') }
  end
end
