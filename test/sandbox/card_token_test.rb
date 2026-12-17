# typed: true
# frozen_string_literal: true

require 'test_helper'

class CardTokenTest < Minitest::Test
  include TestSupport

  CardToken = EspagoClient::Sandbox::CardToken
  CardTokenError = EspagoClient::Sandbox::CardTokenError

  URL = 'https://sandbox.espago.com/api/tokens'

  def setup
    stub_request(:post, URL).to_return(status: 201, body: fixture('token'))
  end

  def test_posts_the_test_card_form_encoded_with_the_public_key
    token = CardToken.new(public_key: 'pk_test')

    assert_requested(:post, URL, headers: { 'Authorization' => "Basic #{['pk_test:'].pack('m0')}" }) do |sent|
      assert_equal(
        {
          'card[first_name]'         => 'John',
          'card[last_name]'          => 'Doe',
          'card[number]'             => '4012000000020006',
          'card[verification_value]' => '123',
          'card[year]'               => (Time.now.year + 5).to_s,
          'card[month]'              => '1',
        },
        URI.decode_www_form(sent.body.to_s).to_h,
      )
    end
    assert_equal 'cc_a341MGIBeIsycJLBI', token.to_s
    assert_equal '0006', token.token.card&.last4
  end

  def test_rejected_card_expires_in_a_month_the_sandbox_rejects
    CardToken.new(public_key: 'pk_test', scenario: :rejected)

    assert_requested(:post, URL) { |sent| URI.decode_www_form(sent.body.to_s).to_h['card[month]'] == '10' }
  end

  def test_an_unknown_scenario_raises_without_calling_the_sandbox
    assert_raises(ArgumentError) { CardToken.new(public_key: 'pk_test', scenario: :declined) }
    assert_not_requested :post, URL
  end

  def test_raises_when_the_sandbox_does_not_create_a_token
    stub_request(:post, URL).to_return(status: 401, body: '{"error":"Invalid authentication credentials."}')

    error = assert_raises(CardTokenError) { CardToken.new(public_key: 'pk_wrong') }
    assert_equal 'the sandbox answered 401 to the card token request', error.message
  end

  def test_raises_when_the_sandbox_answers_with_malformed_json
    stub_request(:post, URL).to_return(status: 201, body: '<html>')

    assert_raises(CardTokenError) { CardToken.new(public_key: 'pk_test') }
  end

  def test_raises_when_the_sandbox_cannot_be_reached
    stub_request(:post, URL).to_timeout

    assert_raises(CardTokenError) { CardToken.new(public_key: 'pk_test') }
  end
end
