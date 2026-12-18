# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeGetTest < Minitest::Test
  include TestSupport

  def test_gets_the_charge_without_a_body
    stub_request(:get, "#{BASE_URL}/api/charges/pay_a29zMWhroJ8j9BZv").to_return(status: 200, body: fixture('charge_executed_apple_pay'))

    request = EspagoClient::Request::Charge::Get.new(env: build_env, charge_id: 'pay_a29zMWhroJ8j9BZv')
    response = request.call.response

    assert_nil request.body
    assert_predicate response, :request_succeeded?

    charge = response.body #: as !nil

    assert_predicate charge, :executed?
  end

  def test_escapes_the_charge_id
    request = EspagoClient::Request::Charge::Get.new(env: build_env, charge_id: '../clients/cli_1')

    assert_equal 'api/charges/..%2Fclients%2Fcli_1', request.path
  end

  def test_refuses_an_empty_charge_id
    error = assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Get.new(env: build_env, charge_id: '') }

    assert_match(/charge_id/, error.message)
  end
end
