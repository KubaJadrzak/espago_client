# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeReverseTest < Minitest::Test
  include TestSupport

  def test_deletes_the_charge_and_parses_the_reversed_charge
    url = "#{BASE_URL}/api/charges/pay_9d0MB60taOJrWmqn"
    stub_request(:delete, url).to_return(status: 200, body: fixture('charge_reversed'))

    request = EspagoClient::Request::Charge::Reverse.new(env: build_env, charge_id: 'pay_9d0MB60taOJrWmqn')
    response = request.call.response

    assert_nil request.body
    assert_requested :delete, url

    charge = response.body #: as !nil

    assert_predicate charge, :reversed?
  end

  def test_refuses_an_empty_charge_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Reverse.new(env: build_env, charge_id: '') }
  end
end
