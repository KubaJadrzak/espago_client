# typed: true
# frozen_string_literal: true

require 'test_helper'

class RefundGetByExternalIdTest < Minitest::Test
  include TestSupport

  def test_gets_the_refund_by_its_external_id
    url = "#{BASE_URL}/api/charges/pay_a34Q8HZM87PRyrEC/refunds/external_id/probe_rfd_1797545839"
    stub_request(:get, url).to_return(status: 200, body: fixture('refund'))

    request = EspagoClient::Request::Refund::GetByExternalId.new(env: build_env, charge_id: 'pay_a34Q8HZM87PRyrEC', external_id: 'probe_rfd_1797545839')
    refund = request.call.response.body #: as !nil

    assert_requested :get, url
    assert_equal %w[rfd_six_a34Uy2m9XXsIuJL7 probe_rfd_1797545839], [refund.id, refund.external_id]
  end

  def test_an_unknown_external_id_is_a_failure
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1/refunds/external_id/refund_404").to_return(status: 404, body: '')

    response = EspagoClient::Request::Refund::GetByExternalId.new(env: build_env, charge_id: 'pay_1', external_id: 'refund_404').call.response

    assert_predicate response, :request_failed?
    assert_empty response.api_errors
  end

  def test_escapes_the_external_id
    request = EspagoClient::Request::Refund::GetByExternalId.new(env: build_env, charge_id: 'pay_1', external_id: 'refund/1')

    assert_equal 'api/charges/pay_1/refunds/external_id/refund%2F1', request.path
  end

  def test_refuses_empty_ids
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::GetByExternalId.new(env: build_env, charge_id: '', external_id: 'refund_1') }
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::GetByExternalId.new(env: build_env, charge_id: 'pay_1', external_id: '') }
  end
end
