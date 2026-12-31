# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeGetTest < Minitest::Test
  #: -> void
  def test_gets_the_charge_without_a_body
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_a29zMWhroJ8j9BZv')
      .to_return(status: 200, body: File.read('test/fixtures/charge_executed_apple_pay.json'))

    request = EspagoClient::Request::Charge::Get.new(env:, charge_id: 'pay_a29zMWhroJ8j9BZv')
    response = request.call.response

    assert_nil request.body
    assert_instance_of EspagoClient::Response::Charge, response
    assert_predicate response, :request_succeeded?

    charge = response.body #: as !nil

    assert_predicate charge, :executed?
  end

  #: -> void
  def test_escapes_the_charge_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Charge::Get.new(env:, charge_id: '../clients/cli_1')

    assert_equal 'api/charges/..%2Fclients%2Fcli_1', request.path
  end

  #: -> void
  def test_refuses_an_empty_charge_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    error = assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Get.new(env:, charge_id: '') }

    assert_match(/charge_id/, error.message)
  end
end
