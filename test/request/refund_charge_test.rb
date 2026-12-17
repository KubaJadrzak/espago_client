# typed: true
# frozen_string_literal: true

require 'test_helper'

class RefundChargeTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/charges/pay_9d0qcbd9wGrf4WtM/refund".freeze

  def test_full_refund_sends_no_body
    stub_request(:post, URL).to_return(status: 201, body: fixture('charge_refunded'))

    request = EspagoClient::Request::RefundCharge.new(env: build_env, charge_id: 'pay_9d0qcbd9wGrf4WtM')
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, URL) { |sent| sent.body.nil? || sent.body.empty? }

    charge = response.body #: as !nil

    assert_predicate charge, :refunded?
    assert_equal BigDecimal('39.99'), charge.refunded_amount
  end

  def test_partial_refund_sends_the_amount
    stub_request(:post, URL).to_return(status: 201, body: fixture('charge_refunded'))

    request = EspagoClient::Request::RefundCharge.new(env: build_env, charge_id: 'pay_9d0qcbd9wGrf4WtM') { |b| b.amount = BigDecimal('10') }
    request.call

    assert_requested :post, URL, body: '{"amount":"10.00"}'
  end

  def test_refuses_an_empty_charge_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::RefundCharge.new(env: build_env, charge_id: '') }
  end
end
