# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeReverseTest < Minitest::Test
  #: -> void
  def test_deletes_the_charge_and_parses_the_reversed_charge
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:delete, 'https://sandbox.espago.com/api/charges/pay_9d0MB60taOJrWmqn')
      .to_return(status: 200, body: File.read('test/fixtures/charge_reversed.json'))

    request = EspagoClient::Request::Charge::Reverse.new(env:, charge_id: 'pay_9d0MB60taOJrWmqn')
    response = request.call.response

    assert_nil request.body
    assert_requested :delete, 'https://sandbox.espago.com/api/charges/pay_9d0MB60taOJrWmqn'
    assert_instance_of EspagoClient::Response::Charge, response

    charge = response.body #: as !nil

    assert_predicate charge, :reversed?
  end

  #: -> void
  def test_refuses_an_empty_charge_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Reverse.new(env:, charge_id: '') }
  end
end
