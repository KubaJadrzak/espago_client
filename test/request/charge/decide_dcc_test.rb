# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeDecideDccTest < Minitest::Test
  #: -> void
  def test_sends_the_decision_and_parses_the_charge
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_7724xNjCpNPWYevy/dcc_decision')
      .to_return(status: 201, body: File.read('test/fixtures/charge_completed.json'))

    request = EspagoClient::Request::Charge::DecideDcc.new(env:, charge_id: 'pay_7724xNjCpNPWYevy') { |b| b.decision = 'Y' }
    response = request.call.response

    assert_requested :post, 'https://sandbox.espago.com/api/charges/pay_7724xNjCpNPWYevy/dcc_decision', body: '{"decision":"Y"}'
    assert_instance_of EspagoClient::Response::Charge, response
    assert_predicate response, :request_succeeded?
  end

  #: -> void
  def test_reads_the_errors_espago_sends_as_a_bare_array
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    raw_body = '[{"code":"charge:not_possible_decision","message":"Charge - DCC decision is not possible","param":"charge","type":"invalid_request_error"}]'
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_7724xNjCpNPWYevy/dcc_decision').to_return(status: 422, body: raw_body)

    request = EspagoClient::Request::Charge::DecideDcc.new(env:, charge_id: 'pay_7724xNjCpNPWYevy') { |b| b.decision = 'N' }
    response = request.call.response

    assert_predicate response, :request_failed?
    assert_equal ['charge:not_possible_decision'], response.api_errors.map(&:code)
  end

  #: -> void
  def test_refuses_an_empty_charge_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::DecideDcc.new(env:, charge_id: '') { |b| b.decision = 'Y' } }
  end
end
