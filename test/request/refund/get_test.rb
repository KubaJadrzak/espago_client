# typed: strict
# frozen_string_literal: true

require 'test_helper'

class RefundGetTest < Minitest::Test
  #: -> void
  def test_gets_the_refund
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_a34Q8HZM87PRyrEC/refunds/rfd_six_a34Uy2m9XXsIuJL7')
      .to_return(status: 200, body: File.read('test/fixtures/refund.json'))

    request = EspagoClient::Request::Refund::Get.new(env:, charge_id: 'pay_a34Q8HZM87PRyrEC', refund_id: 'rfd_six_a34Uy2m9XXsIuJL7')
    response = request.call.response

    assert_nil request.body
    assert_requested :get, 'https://sandbox.espago.com/api/charges/pay_a34Q8HZM87PRyrEC/refunds/rfd_six_a34Uy2m9XXsIuJL7'
    assert_instance_of EspagoClient::Response::Refund, response

    refund = response.body #: as !nil

    assert_equal 'rfd_six_a34Uy2m9XXsIuJL7', refund.id
    assert_equal BigDecimal('1.00'), refund.amount
    assert_equal 'executed', refund.state
    assert_equal 'probe_rfd_1797545839', refund.external_id
    assert_equal Time.at(1_797_545_840), refund.created_at
  end

  #: -> void
  def test_an_unknown_refund_is_a_failure
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_a34Q8HZM87PRyrEC/refunds/rfd_404').to_return(status: 404, body: '')

    response = EspagoClient::Request::Refund::Get.new(env:, charge_id: 'pay_a34Q8HZM87PRyrEC', refund_id: 'rfd_404').call.response

    assert_predicate response, :request_failed?
    assert_equal 404, response.http_status
  end

  #: -> void
  def test_refuses_empty_ids
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::Get.new(env:, charge_id: '', refund_id: 'rfd_1') }
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::Get.new(env:, charge_id: 'pay_1', refund_id: '') }
  end
end
