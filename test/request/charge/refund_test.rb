# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeRefundTest < Minitest::Test
  #: -> void
  def test_full_refund_sends_no_body
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_9d0qcbd9wGrf4WtM/refund')
      .to_return(status: 201, body: File.read('test/fixtures/charge_refunded.json'))

    request = EspagoClient::Request::Charge::Refund.new(env:, charge_id: 'pay_9d0qcbd9wGrf4WtM')
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, 'https://sandbox.espago.com/api/charges/pay_9d0qcbd9wGrf4WtM/refund') { |sent| sent.body.nil? || sent.body.empty? }
    assert_instance_of EspagoClient::Response::ChargeRefund, response

    charge = response.body #: as !nil

    assert_predicate charge, :refunded?
    assert_equal BigDecimal('39.99'), charge.refunded_amount
  end

  #: -> void
  def test_partial_refund_sends_the_amount
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_9d0qcbd9wGrf4WtM/refund')
      .to_return(status: 201, body: File.read('test/fixtures/charge_refunded.json'))

    request = EspagoClient::Request::Charge::Refund.new(env:, charge_id: 'pay_9d0qcbd9wGrf4WtM') { |b| b.amount = BigDecimal('10') }
    request.call

    assert_requested :post, 'https://sandbox.espago.com/api/charges/pay_9d0qcbd9wGrf4WtM/refund', body: '{"amount":"10.00"}'
  end

  #: -> void
  def test_partial_refund_with_an_external_id_answers_the_refund
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_9d0qcbd9wGrf4WtM/refund')
      .to_return(status: 201, body: File.read('test/fixtures/charge_refunded_partially.json'))

    request = EspagoClient::Request::Charge::Refund.new(env:, charge_id: 'pay_9d0qcbd9wGrf4WtM') do |b|
      b.amount = BigDecimal('1')
      b.external_id = 'probe_rfd_1797545839'
    end
    charge = request.call.response.body #: as !nil
    refund = charge.last_refund #: as !nil

    assert_requested(
      :post,
      'https://sandbox.espago.com/api/charges/pay_9d0qcbd9wGrf4WtM/refund',
      body: '{"amount":"1.00","external_id":"probe_rfd_1797545839"}',
    )
    assert_equal 'rfd_six_a34Uy2m9XXsIuJL7', refund.id
    assert_equal 'probe_rfd_1797545839', refund.external_id
  end

  #: -> void
  def test_refuses_an_empty_charge_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Refund.new(env:, charge_id: '') }
  end
end
