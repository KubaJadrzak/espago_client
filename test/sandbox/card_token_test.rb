# typed: strict
# frozen_string_literal: true

require 'test_helper'

class CardTokenTest < Minitest::Test
  CardToken = EspagoClient::Sandbox::CardToken
  CardTokenError = EspagoClient::Sandbox::CardTokenError

  #: -> void
  def test_posts_the_test_card_form_encoded_with_the_public_key
    stub_request(:post, 'https://sandbox.espago.com/api/tokens').to_return(status: 201, body: File.read('test/fixtures/token.json'))

    token = CardToken.new(public_key: 'pk_test')

    expected_card = {
      'card[first_name]'         => 'John',
      'card[last_name]'          => 'Doe',
      'card[number]'             => '4012000000020006',
      'card[verification_value]' => '123',
      'card[year]'               => (Time.now.year + 5).to_s,
      'card[month]'              => '1',
    }

    assert_requested(
      :post,
      'https://sandbox.espago.com/api/tokens',
      headers: {
        'Authorization' => 'Basic cGtfdGVzdDo=',
        'Accept'        => 'application/vnd.espago.v3+json',
        'Content-Type'  => 'application/x-www-form-urlencoded',
        'User-Agent'    => "espago_client/#{EspagoClient::VERSION}",
      },
    ) { |sent| assert_equal expected_card, URI.decode_www_form(sent.body).to_h }
    assert_equal 'cc_a341MGIBeIsycJLBI', token.to_s
    assert_equal '0006', token.token.card&.last4
  end

  #: -> void
  def test_rejected_card_expires_in_a_month_the_sandbox_rejects
    stub_request(:post, 'https://sandbox.espago.com/api/tokens').to_return(status: 201, body: File.read('test/fixtures/token.json'))

    CardToken.new(public_key: 'pk_test', scenario: :rejected)

    assert_requested(:post, 'https://sandbox.espago.com/api/tokens') { |sent| URI.decode_www_form(sent.body).to_h['card[month]'] == '10' }
  end

  #: -> void
  def test_an_unknown_scenario_raises_without_calling_the_sandbox
    error = assert_raises(ArgumentError) { CardToken.new(public_key: 'pk_test', scenario: :declined) }

    assert_equal 'unknown EspagoClient::Sandbox::CardToken scenario :declined, expected one of: accepted, rejected', error.message
    assert_not_requested :post, 'https://sandbox.espago.com/api/tokens'
  end

  #: -> void
  def test_raises_when_the_sandbox_does_not_create_a_token
    stub_request(:post, 'https://sandbox.espago.com/api/tokens').to_return(status: 401, body: '{"error":"Invalid authentication credentials."}')

    error = assert_raises(CardTokenError) { CardToken.new(public_key: 'pk_wrong') }

    assert_equal 'the sandbox answered 401', error.message
  end

  #: -> void
  def test_raises_when_the_sandbox_answers_without_a_token
    stub_request(:post, 'https://sandbox.espago.com/api/tokens').to_return(status: 201, body: '{}')

    error = assert_raises(CardTokenError) { CardToken.new(public_key: 'pk_test') }

    assert_equal 'the sandbox answered without a token', error.message
  end

  #: -> void
  def test_raises_when_the_sandbox_answers_with_malformed_json
    stub_request(:post, 'https://sandbox.espago.com/api/tokens').to_return(status: 201, body: '<html>')

    error = assert_raises(CardTokenError) { CardToken.new(public_key: 'pk_test') }

    assert_match(/\Athe sandbox answered with malformed JSON: /, error.message)
  end

  #: -> void
  def test_raises_when_the_sandbox_cannot_be_reached
    stub_request(:post, 'https://sandbox.espago.com/api/tokens').to_timeout

    error = assert_raises(CardTokenError) { CardToken.new(public_key: 'pk_test') }

    assert_match(/\Athe sandbox could not be reached: /, error.message)
  end

  #: -> void
  def test_card_token_errors_are_espago_client_errors
    assert_operator CardTokenError, :<, EspagoClient::Error
  end
end
