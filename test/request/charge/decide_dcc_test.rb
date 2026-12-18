# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeDecideDccTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/charges/pay_7724xNjCpNPWYevy/dcc_decision".freeze

  def test_sends_the_decision_and_parses_the_charge
    stub_request(:post, URL).to_return(status: 201, body: fixture('charge_completed'))

    request = EspagoClient::Request::Charge::DecideDcc.new(env: build_env, charge_id: 'pay_7724xNjCpNPWYevy') { |b| b.decision = 'Y' }
    response = request.call.response

    assert_requested :post, URL, body: '{"decision":"Y"}'
    assert_predicate response, :request_succeeded?
  end

  def test_reads_the_errors_espago_sends_as_a_bare_array
    raw_body = '[{"code":"charge:not_possible_decision","message":"Charge - DCC decision is not possible","param":"charge","type":"invalid_request_error"}]'
    stub_request(:post, URL).to_return(status: 422, body: raw_body)

    request = EspagoClient::Request::Charge::DecideDcc.new(env: build_env, charge_id: 'pay_7724xNjCpNPWYevy') { |b| b.decision = 'N' }
    response = request.call.response

    assert_predicate response, :request_failed?
    assert_equal ['charge:not_possible_decision'], response.api_errors.map(&:code)
  end

  def test_refuses_an_empty_charge_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::DecideDcc.new(env: build_env, charge_id: '') { |b| b.decision = 'Y' } }
  end
end
