# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeCompleteTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/charges/pay_a34Fn1n-QbuN1KYO/complete".freeze

  def test_capturing_the_whole_preauthorization_sends_no_body
    stub_request(:post, URL).to_return(status: 201, body: fixture('charge_completed'))

    request = EspagoClient::Request::Charge::Complete.new(env: build_env, charge_id: 'pay_a34Fn1n-QbuN1KYO')
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, URL) { |sent| sent.body.nil? || sent.body.empty? }

    charge = response.body #: as !nil

    assert_predicate charge, :executed?
  end

  def test_capturing_part_sends_the_amount
    stub_request(:post, URL).to_return(status: 201, body: fixture('charge_completed'))

    request = EspagoClient::Request::Charge::Complete.new(env: build_env, charge_id: 'pay_a34Fn1n-QbuN1KYO') { |b| b.amount = BigDecimal('8') }
    charge = request.call.response.body #: as !nil

    assert_requested :post, URL, body: '{"amount":"8.00"}'
    assert_equal BigDecimal('8.00'), charge.amount
  end

  def test_a_charge_that_is_not_preauthorized_is_a_failure
    raw_body = '{"errors":[{"code":"charge:not_completable","message":"Charge is not completable","param":"charge","type":"invalid_request_error"}]}'
    stub_request(:post, URL).to_return(status: 422, body: raw_body)

    response = EspagoClient::Request::Charge::Complete.new(env: build_env, charge_id: 'pay_a34Fn1n-QbuN1KYO').call.response

    assert_predicate response, :request_failed?
    assert_equal ['charge:not_completable'], response.api_errors.map(&:code)
  end

  def test_refuses_an_empty_charge_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Complete.new(env: build_env, charge_id: '') }
  end
end
