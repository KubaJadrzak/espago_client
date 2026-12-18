# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeCreateTest < Minitest::Test
  include TestSupport

  def test_builds_the_body_from_the_block
    request = EspagoClient::Request::Charge::Create.new(env: build_env) do |b|
      b.amount = BigDecimal('49.9')
      b.currency = 'PLN'
      b.description = 'pay_1'
      b.card = 'cc_1'
      b.cof = 'storing'
      b.skip_email = false
    end

    assert_equal '{"amount":"49.90","currency":"PLN","description":"pay_1","card":"cc_1","skip_email":false,"cof":"storing"}', request.body.to_json
  end

  def test_sends_raw_card_data_as_an_object
    request = EspagoClient::Request::Charge::Create.new(env: build_env) do |b|
      b.card = EspagoClient::Model::CardData.new(
        first_name: 'John', last_name: 'Doe', number: '4012000000020006', verification_value: '123', year: 2031, month: 1,
      )
    end

    expected = { 'first_name' => 'John', 'last_name' => 'Doe', 'number' => '4012000000020006', 'verification_value' => '123', 'year' => 2031, 'month' => 1 }

    assert_equal expected, JSON.parse(request.body.to_json)['card']
  end

  def test_forwards_an_encoded_wallet_token_unchanged
    token = 'eyJkYXRhIjoiM25uTHowdDdQ'
    request = EspagoClient::Request::Charge::Create.new(env: build_env) do |b|
      b.channel = 'elavon_google_pay'
      b.google_pay = token
    end

    assert_equal '{"channel":"elavon_google_pay","google_pay":"eyJkYXRhIjoiM25uTHowdDdQ"}', request.body.to_json
  end

  def test_forwards_a_decrypted_wallet_payload_unchanged
    payload = { 'applicationPrimaryAccountNumber' => '4012000000020006', 'eciIndicator' => '05' }
    request = EspagoClient::Request::Charge::Create.new(env: build_env) do |b|
      b.channel = 'elavon_apple_pay'
      b.apple_pay = payload
    end

    assert_equal({ 'channel' => 'elavon_apple_pay', 'apple_pay' => payload }, JSON.parse(request.body.to_json))
  end

  def test_posts_to_charges_and_parses_the_charge
    stub_request(:post, "#{BASE_URL}/api/charges").to_return(status: 201, body: fixture('charge_new'))

    request = EspagoClient::Request::Charge::Create.new(env: build_env) { |b| b.amount = 10 }
    response = request.call.response

    assert_requested :post, "#{BASE_URL}/api/charges", body: '{"amount":"10.00"}'
    assert_predicate response, :request_succeeded?

    charge = response.body #: as !nil

    assert_instance_of EspagoClient::Model::Charge, charge
    assert_predicate charge, :new?
  end

  def test_returns_espagos_errors_when_it_rejects_the_request
    raw_body = '{"errors":[{"code":"card:blank","message":"Card is blank","param":"card","type":"invalid_request_error"}]}'
    stub_request(:post, "#{BASE_URL}/api/charges").to_return(status: 422, body: raw_body)

    request = EspagoClient::Request::Charge::Create.new(env: build_env) { |b| b.amount = 10 }
    response = request.call.response

    assert_predicate response, :request_failed?
    assert_equal ['card:blank'], response.api_errors.map(&:code)
  end

  def test_a_charge_espago_sent_that_cannot_be_parsed_is_uncertain
    stub_request(:post, "#{BASE_URL}/api/charges").to_return(status: 201, body: '{"id":"pay_1","amount":"ten"}')

    request = EspagoClient::Request::Charge::Create.new(env: build_env) { |b| b.amount = 10 }
    response = request.call.response

    assert_predicate response, :request_uncertain?
    assert_equal :parse_error, response.http_error
  end
end
