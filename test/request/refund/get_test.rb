# typed: true
# frozen_string_literal: true

require 'test_helper'

class RefundGetTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/charges/pay_a34Q8HZM87PRyrEC/refunds/rfd_six_a34Uy2m9XXsIuJL7".freeze

  def test_gets_the_refund
    stub_request(:get, URL).to_return(status: 200, body: fixture('refund'))

    request = EspagoClient::Request::Refund::Get.new(env: build_env, charge_id: 'pay_a34Q8HZM87PRyrEC', refund_id: 'rfd_six_a34Uy2m9XXsIuJL7')
    refund = request.call.response.body #: as !nil

    assert_nil request.body
    assert_requested :get, URL
    assert_equal 'rfd_six_a34Uy2m9XXsIuJL7', refund.id
    assert_equal BigDecimal('1.00'), refund.amount
    assert_equal 'executed', refund.state
    assert_equal 'probe_rfd_1797545839', refund.external_id
    assert_equal Time.at(1_797_545_840), refund.created_at
  end

  def test_an_unknown_refund_is_a_failure
    stub_request(:get, URL).to_return(status: 404, body: '')

    response = EspagoClient::Request::Refund::Get.new(env: build_env, charge_id: 'pay_a34Q8HZM87PRyrEC', refund_id: 'rfd_six_a34Uy2m9XXsIuJL7').call.response

    assert_predicate response, :request_failed?
    assert_equal 404, response.http_status
  end

  def test_refuses_empty_ids
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::Get.new(env: build_env, charge_id: '', refund_id: 'rfd_1') }
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::Get.new(env: build_env, charge_id: 'pay_1', refund_id: '') }
  end
end
