# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeGetByExternalIdTest < Minitest::Test
  include TestSupport

  def test_gets_the_charge_by_its_external_id
    url = "#{BASE_URL}/api/charges/external_id/probe_ext_1797545268"
    stub_request(:get, url).to_return(status: 200, body: fixture('charge_completed'))

    request = EspagoClient::Request::Charge::GetByExternalId.new(env: build_env, external_id: 'probe_ext_1797545268')
    charge = request.call.response.body #: as !nil

    assert_nil request.body
    assert_requested :get, url
    assert_equal %w[pay_a34Fn1n-QbuN1KYO probe_ext_1797545268], [charge.id, charge.external_id]
  end

  def test_an_unknown_external_id_is_a_failure
    stub_request(:get, "#{BASE_URL}/api/charges/external_id/order_404").to_return(status: 404, body: '')

    response = EspagoClient::Request::Charge::GetByExternalId.new(env: build_env, external_id: 'order_404').call.response

    assert_predicate response, :request_failed?
    assert_equal 404, response.http_status
    assert_empty response.api_errors
  end

  def test_escapes_the_external_id
    request = EspagoClient::Request::Charge::GetByExternalId.new(env: build_env, external_id: 'order/1')

    assert_equal 'api/charges/external_id/order%2F1', request.path
  end

  def test_refuses_an_empty_external_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::GetByExternalId.new(env: build_env, external_id: '') }
  end
end
