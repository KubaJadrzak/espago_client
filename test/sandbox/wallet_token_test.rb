# typed: strict
# frozen_string_literal: true

require 'test_helper'

class WalletTokenTest < Minitest::Test
  ApplePayToken = EspagoClient::Sandbox::ApplePayToken
  GooglePayToken = EspagoClient::Sandbox::GooglePayToken
  WalletTokenError = EspagoClient::Sandbox::WalletTokenError

  #: -> void
  def test_apple_pay_offers_the_generators_presets
    expected = %i[elavon_success elavon_rejected elavon_eisop_success elavon_eisop_rejected six_success six_rejected]

    assert_equal expected, ApplePayToken::SCENARIOS.keys
  end

  #: -> void
  def test_google_pay_offers_the_generators_presets
    expected = %i[
      elavon_cryptogram_success
      elavon_cryptogram_rejected
      elavon_pan_only
      elavon_eisop_cryptogram_success
      elavon_eisop_cryptogram_rejected
      elavon_eisop_pan_only
      six_cryptogram_success
      six_cryptogram_rejected
      six_pan_only
    ]

    assert_equal expected, GooglePayToken::SCENARIOS.keys
  end

  #: -> void
  def test_apple_pay_success_encrypts_the_test_card_for_the_amount_in_minor_units
    stub_request(:post, 'https://start.espago.com/api/apple_pay_token').to_return(status: 201, body: '{"json":"{\"version\":\"EC_v1\"}"}')

    token = ApplePayToken.new(amount: BigDecimal('49.99'), scenario: :elavon_success)

    expected_body = {
      'pan'              => '4012000000020006',
      'cryptogram'       => 'AAABBIIFmAAAAAAAAAAAAAAAAAA=',
      'expiration_month' => 1,
      'expiration_year'  => Time.now.year + 5,
      'amount'           => 4999,
    }

    assert_requested(
      :post,
      'https://start.espago.com/api/apple_pay_token',
      headers: {
        'Accept'       => 'application/json',
        'Content-Type' => 'application/json',
        'User-Agent'   => "espago_client/#{EspagoClient::VERSION}",
      },
    ) { |sent| assert_equal expected_body, JSON.parse(sent.body) }
    assert_equal '{"version":"EC_v1"}', token.to_s.unpack1('m0')
  end

  #: -> void
  def test_apple_pay_elavon_rejected_keeps_the_card_and_changes_the_cryptogram_and_month
    stub_request(:post, 'https://start.espago.com/api/apple_pay_token').to_return(status: 201, body: '{"json":"{\"version\":\"EC_v1\"}"}')

    ApplePayToken.new(amount: 10, scenario: :elavon_rejected)

    expected_body = {
      'pan'              => '4012000000020006',
      'cryptogram'       => 'AAAAAAAAAAAAAAAAAAAAAAAAAAA=',
      'expiration_month' => 10,
      'expiration_year'  => Time.now.year + 5,
      'amount'           => 1000,
    }

    assert_requested(:post, 'https://start.espago.com/api/apple_pay_token') { |sent| assert_equal expected_body, JSON.parse(sent.body) }
  end

  #: -> void
  def test_apple_pay_six_rejected_uses_the_rejected_card
    stub_request(:post, 'https://start.espago.com/api/apple_pay_token').to_return(status: 201, body: '{"json":"{\"version\":\"EC_v1\"}"}')

    ApplePayToken.new(amount: 10, scenario: :six_rejected)

    expected_body = {
      'pan'              => '9010403153150003',
      'cryptogram'       => 'AAAAAAAAAAAAAAAAAAAAAAAAAAA=',
      'expiration_month' => 1,
      'expiration_year'  => Time.now.year + 5,
      'amount'           => 1000,
    }

    assert_requested(:post, 'https://start.espago.com/api/apple_pay_token') { |sent| assert_equal expected_body, JSON.parse(sent.body) }
  end

  #: -> void
  def test_google_pay_pan_only_is_issued_for_the_envs_merchant_without_a_cryptogram
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://start.espago.com/api/google_pay_token').to_return(status: 201, body: '{"json":"{\"version\":\"EC_v1\"}"}')

    token = GooglePayToken.new(env:, scenario: :elavon_pan_only)

    expected_body = {
      'pan'                 => '4012000000020006',
      'cryptogram'          => false,
      'expiration_month'    => 1,
      'expiration_year'     => Time.now.year + 5,
      'gateway_merchant_id' => 'ms_app',
    }

    assert_requested(:post, 'https://start.espago.com/api/google_pay_token') { |sent| assert_equal expected_body, JSON.parse(sent.body) }
    assert_equal '{"version":"EC_v1"}', token.to_s.unpack1('m0')
  end

  #: -> void
  def test_google_pay_elavon_cryptogram_rejected_keeps_the_card_and_changes_the_cryptogram_and_month
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://start.espago.com/api/google_pay_token').to_return(status: 201, body: '{"json":"{\"version\":\"EC_v1\"}"}')

    GooglePayToken.new(env:, scenario: :elavon_cryptogram_rejected)

    expected_body = {
      'pan'                 => '4012000000020006',
      'cryptogram'          => 'AAAAAAAAAAAAAAAAAAAAAAAAAAA=',
      'expiration_month'    => 10,
      'expiration_year'     => Time.now.year + 5,
      'gateway_merchant_id' => 'ms_app',
    }

    assert_requested(:post, 'https://start.espago.com/api/google_pay_token') { |sent| assert_equal expected_body, JSON.parse(sent.body) }
  end

  #: -> void
  def test_google_pay_elavon_eisop_cryptogram_success_sends_the_cryptogram
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://start.espago.com/api/google_pay_token').to_return(status: 201, body: '{"json":"{\"version\":\"EC_v1\"}"}')

    GooglePayToken.new(env:, scenario: :elavon_eisop_cryptogram_success)

    expected_body = {
      'pan'                 => '4012000000020006',
      'cryptogram'          => 'AAABBIIFmAAAAAAAAAAAAAAAAAA=',
      'expiration_month'    => 1,
      'expiration_year'     => Time.now.year + 5,
      'gateway_merchant_id' => 'ms_app',
    }

    assert_requested(:post, 'https://start.espago.com/api/google_pay_token') { |sent| assert_equal expected_body, JSON.parse(sent.body) }
  end

  #: -> void
  def test_an_unknown_scenario_raises_without_calling_the_generator
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    error = assert_raises(ArgumentError) { GooglePayToken.new(env:, scenario: :elavon_success) }

    assert_includes error.message, ':elavon_success'
    assert_includes error.message, 'elavon_pan_only'
    assert_not_requested :post, 'https://start.espago.com/api/google_pay_token'
  end

  #: -> void
  def test_raises_when_the_generator_does_not_create_a_token
    stub_request(:post, 'https://start.espago.com/api/apple_pay_token').to_return(status: 422, body: '{}')

    error = assert_raises(WalletTokenError) { ApplePayToken.new(amount: 10, scenario: :elavon_success) }

    assert_equal 'the wallet token generator answered 422', error.message
  end

  #: -> void
  def test_raises_when_the_generator_answers_without_a_token
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    ['{}', '{"json":null}', '{"json":""}', '{"json":{"version":"EC_v1"}}'].each do |raw_body|
      stub_request(:post, 'https://start.espago.com/api/google_pay_token').to_return(status: 201, body: raw_body)

      error = assert_raises(WalletTokenError) { GooglePayToken.new(env:, scenario: :elavon_pan_only) }

      assert_equal 'the wallet token generator answered without a token', error.message
    end
  end

  #: -> void
  def test_raises_when_the_generator_answers_with_malformed_json
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://start.espago.com/api/google_pay_token').to_return(status: 201, body: '<html>')

    error = assert_raises(WalletTokenError) { GooglePayToken.new(env:, scenario: :elavon_pan_only) }

    assert_match(/\Athe wallet token generator answered with malformed JSON: /, error.message)
  end

  #: -> void
  def test_raises_when_the_generator_cannot_be_reached
    stub_request(:post, 'https://start.espago.com/api/apple_pay_token').to_timeout

    error = assert_raises(WalletTokenError) { ApplePayToken.new(amount: 10, scenario: :elavon_success) }

    assert_match(/\Athe wallet token generator could not be reached: /, error.message)
  end

  #: -> void
  def test_wallet_token_errors_are_espago_client_errors
    assert_operator WalletTokenError, :<, EspagoClient::Error
  end
end
