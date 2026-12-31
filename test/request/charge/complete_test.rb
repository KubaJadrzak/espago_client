# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeCompleteTest < Minitest::Test
  #: -> void
  def test_capturing_the_whole_preauthorization_sends_no_body
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_a34Fn1n-QbuN1KYO/complete')
      .to_return(status: 201, body: File.read('test/fixtures/charge_completed.json'))

    request = EspagoClient::Request::Charge::Complete.new(env:, charge_id: 'pay_a34Fn1n-QbuN1KYO')
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, 'https://sandbox.espago.com/api/charges/pay_a34Fn1n-QbuN1KYO/complete') { |sent| sent.body.nil? || sent.body.empty? }
    assert_instance_of EspagoClient::Response::Charge, response

    charge = response.body #: as !nil

    assert_predicate charge, :executed?
  end

  #: -> void
  def test_capturing_part_sends_the_amount
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_a34Fn1n-QbuN1KYO/complete')
      .to_return(status: 201, body: File.read('test/fixtures/charge_completed.json'))

    request = EspagoClient::Request::Charge::Complete.new(env:, charge_id: 'pay_a34Fn1n-QbuN1KYO') { |b| b.amount = BigDecimal('8') }
    charge = request.call.response.body #: as !nil

    assert_requested :post, 'https://sandbox.espago.com/api/charges/pay_a34Fn1n-QbuN1KYO/complete', body: '{"amount":"8.00"}'
    assert_equal BigDecimal('8.00'), charge.amount
  end

  #: -> void
  def test_a_charge_that_is_not_preauthorized_is_a_failure
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    raw_body = '{"errors":[{"code":"charge:not_completable","message":"Charge is not completable","param":"charge","type":"invalid_request_error"}]}'
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_a34Fn1n-QbuN1KYO/complete').to_return(status: 422, body: raw_body)

    response = EspagoClient::Request::Charge::Complete.new(env:, charge_id: 'pay_a34Fn1n-QbuN1KYO').call.response

    assert_predicate response, :request_failed?
    assert_equal ['charge:not_completable'], response.api_errors.map(&:code)
  end

  #: -> void
  def test_refuses_an_empty_charge_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Complete.new(env:, charge_id: '') }
  end
end
