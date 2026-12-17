# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeRefundTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/charges/pay_9d0qcbd9wGrf4WtM/refund".freeze

  def test_full_refund_sends_no_body
    stub_request(:post, URL).to_return(status: 201, body: fixture('charge_refunded'))

    request = EspagoClient::Request::Charge::Refund.new(env: build_env, charge_id: 'pay_9d0qcbd9wGrf4WtM')
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, URL) { |sent| sent.body.nil? || sent.body.empty? }

    charge = response.body #: as !nil

    assert_predicate charge, :refunded?
    assert_equal BigDecimal('39.99'), charge.refunded_amount
  end

  def test_partial_refund_sends_the_amount
    stub_request(:post, URL).to_return(status: 201, body: fixture('charge_refunded'))

    request = EspagoClient::Request::Charge::Refund.new(env: build_env, charge_id: 'pay_9d0qcbd9wGrf4WtM') { |b| b.amount = BigDecimal('10') }
    request.call

    assert_requested :post, URL, body: '{"amount":"10.00"}'
  end

  def test_partial_refund_with_an_external_id_answers_the_refund
    stub_request(:post, URL).to_return(status: 201, body: fixture('charge_refunded_partially'))

    request = EspagoClient::Request::Charge::Refund.new(env: build_env, charge_id: 'pay_9d0qcbd9wGrf4WtM') do |b|
      b.amount = BigDecimal('1')
      b.external_id = 'probe_rfd_1797545839'
    end
    charge = request.call.response.body #: as !nil
    refund = charge.last_refund #: as !nil

    assert_requested :post, URL, body: '{"amount":"1.00","external_id":"probe_rfd_1797545839"}'
    assert_equal %w[rfd_six_a34Uy2m9XXsIuJL7 probe_rfd_1797545839], [refund.id, refund.external_id]
  end

  def test_refuses_an_empty_charge_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Refund.new(env: build_env, charge_id: '') }
  end
end
