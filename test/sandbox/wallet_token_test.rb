# typed: true
# frozen_string_literal: true

require 'test_helper'

class WalletTokenTest < Minitest::Test
  include TestSupport

  ApplePayToken = EspagoClient::Sandbox::ApplePayToken
  GooglePayToken = EspagoClient::Sandbox::GooglePayToken
  WalletTokenError = EspagoClient::Sandbox::WalletTokenError

  APPLE_PAY_URL = 'https://start.espago.com/api/apple_pay_token'
  GOOGLE_PAY_URL = 'https://start.espago.com/api/google_pay_token'
  TOKEN = '{"data":"tzTcTcG1Vb9ZX","header":{},"signature":"MIAGCSqG","version":"EC_v1"}'
  CARD_NUMBER = '4012000000020006'
  REJECTED_CARD_NUMBER = '9010403153150003'
  CRYPTOGRAM = 'AAABBIIFmAAAAAAAAAAAAAAAAAA='
  REJECTED_CRYPTOGRAM = 'AAAAAAAAAAAAAAAAAAAAAAAAAAA='

  def setup
    stub_request(:post, APPLE_PAY_URL).to_return(status: 201, body: JSON.generate(json: TOKEN))
    stub_request(:post, GOOGLE_PAY_URL).to_return(status: 201, body: JSON.generate(json: TOKEN))
  end

  def test_apple_pay_offers_the_generators_presets
    expected = %i[elavon_success elavon_rejected elavon_eisop_success elavon_eisop_rejected six_success six_rejected]

    assert_equal expected, ApplePayToken::SCENARIOS.keys
  end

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

  def test_apple_pay_success_encrypts_the_test_card_for_the_amount_in_minor_units
    token = ApplePayToken.new(amount: BigDecimal('49.99'), scenario: :elavon_success)

    assert_apple_pay_requested(pan: CARD_NUMBER, cryptogram: CRYPTOGRAM, expiration_month: 1, amount: 4999)
    assert_equal TOKEN, token.to_s.unpack1('m0')
  end

  def test_apple_pay_elavon_rejected_keeps_the_card_and_changes_the_cryptogram_and_month
    ApplePayToken.new(amount: 10, scenario: :elavon_rejected)

    assert_apple_pay_requested(pan: CARD_NUMBER, cryptogram: REJECTED_CRYPTOGRAM, expiration_month: 10, amount: 1000)
  end

  def test_apple_pay_six_rejected_uses_the_rejected_card
    ApplePayToken.new(amount: 10, scenario: :six_rejected)

    assert_apple_pay_requested(pan: REJECTED_CARD_NUMBER, cryptogram: REJECTED_CRYPTOGRAM, expiration_month: 1, amount: 1000)
  end

  def test_google_pay_pan_only_is_issued_for_the_envs_merchant_without_a_cryptogram
    token = GooglePayToken.new(env: build_env, scenario: :elavon_pan_only)

    assert_google_pay_requested(pan: CARD_NUMBER, cryptogram: false, expiration_month: 1)
    assert_equal [TOKEN].pack('m0'), token.to_s
  end

  def test_google_pay_elavon_cryptogram_rejected_keeps_the_card_and_changes_the_cryptogram_and_month
    GooglePayToken.new(env: build_env, scenario: :elavon_cryptogram_rejected)

    assert_google_pay_requested(pan: CARD_NUMBER, cryptogram: REJECTED_CRYPTOGRAM, expiration_month: 10)
  end

  def test_google_pay_elavon_eisop_cryptogram_success_sends_the_cryptogram
    GooglePayToken.new(env: build_env, scenario: :elavon_eisop_cryptogram_success)

    assert_google_pay_requested(pan: CARD_NUMBER, cryptogram: CRYPTOGRAM, expiration_month: 1)
  end

  def test_an_unknown_scenario_raises_without_calling_the_generator
    error = assert_raises(ArgumentError) { GooglePayToken.new(env: build_env, scenario: :elavon_success) }

    assert_includes error.message, ':elavon_success'
    assert_includes error.message, 'elavon_pan_only'
    assert_not_requested :post, GOOGLE_PAY_URL
  end

  def test_raises_when_the_generator_does_not_create_a_token
    stub_request(:post, APPLE_PAY_URL).to_return(status: 422, body: '{}')

    error = assert_raises(WalletTokenError) { ApplePayToken.new(amount: 10, scenario: :elavon_success) }
    assert_equal 'the wallet token generator answered 422', error.message
  end

  def test_raises_when_the_generator_answers_without_a_token
    stub_request(:post, GOOGLE_PAY_URL).to_return(status: 201, body: '{"json":""}')

    assert_raises(WalletTokenError) { GooglePayToken.new(env: build_env, scenario: :elavon_pan_only) }
  end

  def test_raises_when_the_generators_token_is_not_a_string
    stub_request(:post, GOOGLE_PAY_URL).to_return(status: 201, body: '{"json":{"data":"tzTcTcG1Vb9ZX"}}')

    error = assert_raises(WalletTokenError) { GooglePayToken.new(env: build_env, scenario: :elavon_pan_only) }
    assert_equal 'the wallet token generator answered without a token', error.message
  end

  def test_raises_when_the_generator_answers_with_malformed_json
    stub_request(:post, GOOGLE_PAY_URL).to_return(status: 201, body: '<html>')

    assert_raises(WalletTokenError) { GooglePayToken.new(env: build_env, scenario: :elavon_pan_only) }
  end

  def test_raises_when_the_generator_cannot_be_reached
    stub_request(:post, APPLE_PAY_URL).to_timeout

    assert_raises(WalletTokenError) { ApplePayToken.new(amount: 10, scenario: :elavon_success) }
  end

  def test_wallet_token_errors_are_espago_client_errors
    assert_operator WalletTokenError, :<, EspagoClient::Error
  end

  private

  def assert_apple_pay_requested(**fields)
    expected = { **fields, expiration_year: Time.now.year + 5 }.transform_keys(&:to_s)

    assert_requested(:post, APPLE_PAY_URL) { |req| assert_equal expected, JSON.parse(req.body) }
  end

  def assert_google_pay_requested(**fields)
    expected = { **fields, expiration_year: Time.now.year + 5, gateway_merchant_id: 'ms_app' }.transform_keys(&:to_s)

    assert_requested(:post, GOOGLE_PAY_URL) { |req| assert_equal expected, JSON.parse(req.body) }
  end
end
