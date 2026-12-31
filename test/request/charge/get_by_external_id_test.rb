# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeGetByExternalIdTest < Minitest::Test
  #: -> void
  def test_gets_the_charge_by_its_external_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/external_id/probe_ext_1797545268')
      .to_return(status: 200, body: File.read('test/fixtures/charge_completed.json'))

    request = EspagoClient::Request::Charge::GetByExternalId.new(env:, external_id: 'probe_ext_1797545268')
    response = request.call.response

    assert_nil request.body
    assert_requested :get, 'https://sandbox.espago.com/api/charges/external_id/probe_ext_1797545268'
    assert_instance_of EspagoClient::Response::Charge, response

    charge = response.body #: as !nil

    assert_equal 'pay_a34Fn1n-QbuN1KYO', charge.id
    assert_equal 'probe_ext_1797545268', charge.external_id
  end

  #: -> void
  def test_an_unknown_external_id_is_a_failure
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/external_id/order_404').to_return(status: 404, body: '')

    response = EspagoClient::Request::Charge::GetByExternalId.new(env:, external_id: 'order_404').call.response

    assert_predicate response, :request_failed?
    assert_equal 404, response.http_status
    assert_empty response.api_errors
  end

  #: -> void
  def test_escapes_the_external_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Charge::GetByExternalId.new(env:, external_id: 'order/1')

    assert_equal 'api/charges/external_id/order%2F1', request.path
  end

  #: -> void
  def test_refuses_an_empty_external_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::GetByExternalId.new(env:, external_id: '') }
  end
end
