# typed: strict
# frozen_string_literal: true

require 'test_helper'

class RefundGetByExternalIdTest < Minitest::Test
  #: -> void
  def test_gets_the_refund_by_its_external_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_a34Q8HZM87PRyrEC/refunds/external_id/probe_rfd_1797545839')
      .to_return(status: 200, body: File.read('test/fixtures/refund.json'))

    request = EspagoClient::Request::Refund::GetByExternalId.new(env:, charge_id: 'pay_a34Q8HZM87PRyrEC', external_id: 'probe_rfd_1797545839')
    response = request.call.response

    assert_nil request.body
    assert_requested :get, 'https://sandbox.espago.com/api/charges/pay_a34Q8HZM87PRyrEC/refunds/external_id/probe_rfd_1797545839'
    assert_instance_of EspagoClient::Response::Refund, response

    refund = response.body #: as !nil

    assert_equal 'rfd_six_a34Uy2m9XXsIuJL7', refund.id
    assert_equal 'probe_rfd_1797545839', refund.external_id
  end

  #: -> void
  def test_an_unknown_external_id_is_a_failure
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1/refunds/external_id/refund_404').to_return(status: 404, body: '')

    response = EspagoClient::Request::Refund::GetByExternalId.new(env:, charge_id: 'pay_1', external_id: 'refund_404').call.response

    assert_predicate response, :request_failed?
    assert_empty response.api_errors
  end

  #: -> void
  def test_escapes_the_external_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Refund::GetByExternalId.new(env:, charge_id: 'pay_1', external_id: 'refund/1')

    assert_equal 'api/charges/pay_1/refunds/external_id/refund%2F1', request.path
  end

  #: -> void
  def test_refuses_empty_ids
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::GetByExternalId.new(env:, charge_id: '', external_id: 'refund_1') }
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::GetByExternalId.new(env:, charge_id: 'pay_1', external_id: '') }
  end
end
