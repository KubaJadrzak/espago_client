# typed: true
# frozen_string_literal: true

require 'test_helper'

class ResponseRefundTest < Minitest::Test
  include TestSupport

  CHARGE_PREDICATES = %i[refund_executed? refund_rejected? charge_not_found?].freeze
  REFUND_PREDICATES = %i[refund_executed? refund_rejected? refund_not_found?].freeze

  def build_charge_refund(**result)
    EspagoClient::Response::ChargeRefund.new(build_result(**result))
  end

  def build_refund(**result)
    EspagoClient::Response::Refund.new(build_result(**result))
  end

  def test_reads_the_last_refund_of_the_charge
    { 'charge_refunded_partially' => :refund_executed?, 'charge_refund_executed' => :refund_executed?, 'charge_refund_rejected' => :refund_rejected? }.each do |name, predicate|
      response = build_charge_refund(status: 201, body: fixture(name))

      assert_predicate response, :request_succeeded?
      assert_equal [predicate], true_predicates(response, CHARGE_PREDICATES)
    end
  end

  def test_a_refunded_charge_without_its_last_refund_leaves_the_outcome_open
    assert_empty true_predicates(build_charge_refund(status: 201, body: fixture('charge_refunded')), CHARGE_PREDICATES)
  end

  def test_reads_a_refund
    { 'executed' => :refund_executed?, 'rejected' => :refund_rejected? }.each do |state, predicate|
      assert_equal [predicate], true_predicates(build_refund(status: 200, body: JSON.generate(id: 'rfd_1', state:)), REFUND_PREDICATES)
    end
  end

  def test_404_is_a_missing_charge_or_refund
    assert_equal [:charge_not_found?], true_predicates(build_charge_refund(status: 404, body: ''), CHARGE_PREDICATES)
    assert_equal [:refund_not_found?], true_predicates(build_refund(status: 404, body: ''), REFUND_PREDICATES)
  end

  def test_no_predicate_is_true_without_a_refund
    [{ status: 422, body: '{"errors":[{"code":"charge:not_refundable"}]}' }, { status: 503, body: '' }, { error: :timeout }].each do |result|
      assert_empty true_predicates(build_charge_refund(**result), CHARGE_PREDICATES)
      assert_empty true_predicates(build_refund(**result), REFUND_PREDICATES)
    end
  end
end
