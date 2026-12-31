# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ResponseRefundTest < Minitest::Test
  #: -> void
  def test_reads_an_executed_refund_from_the_last_refund_of_the_charge
    ['test/fixtures/charge_refunded_partially.json', 'test/fixtures/charge_refund_executed.json'].each do |path|
      result = EspagoClient::Connection::Result.new(status: 201, body: File.read(path), error: nil)
      response = EspagoClient::Response::ChargeRefund.new(result)

      assert_predicate response, :request_succeeded?
      assert_predicate response, :refund_executed?
      refute_predicate response, :refund_rejected?
      refute_predicate response, :charge_not_found?
    end
  end

  #: -> void
  def test_reads_a_rejected_refund_from_the_last_refund_of_the_charge
    result = EspagoClient::Connection::Result.new(status: 201, body: File.read('test/fixtures/charge_refund_rejected.json'), error: nil)
    response = EspagoClient::Response::ChargeRefund.new(result)

    assert_predicate response, :request_succeeded?
    refute_predicate response, :refund_executed?
    assert_predicate response, :refund_rejected?
    refute_predicate response, :charge_not_found?
  end

  #: -> void
  def test_a_refunded_charge_without_its_last_refund_leaves_the_outcome_open
    result = EspagoClient::Connection::Result.new(status: 201, body: File.read('test/fixtures/charge_refunded.json'), error: nil)
    response = EspagoClient::Response::ChargeRefund.new(result)

    refute_predicate response, :refund_executed?
    refute_predicate response, :refund_rejected?
    refute_predicate response, :charge_not_found?
  end

  #: -> void
  def test_reads_an_executed_refund
    result = EspagoClient::Connection::Result.new(status: 200, body: '{"id":"rfd_1","state":"executed"}', error: nil)
    response = EspagoClient::Response::Refund.new(result)

    assert_predicate response, :refund_executed?
    refute_predicate response, :refund_rejected?
    refute_predicate response, :refund_not_found?
  end

  #: -> void
  def test_reads_a_rejected_refund
    result = EspagoClient::Connection::Result.new(status: 200, body: '{"id":"rfd_1","state":"rejected"}', error: nil)
    response = EspagoClient::Response::Refund.new(result)

    refute_predicate response, :refund_executed?
    assert_predicate response, :refund_rejected?
    refute_predicate response, :refund_not_found?
  end

  #: -> void
  def test_404_is_a_missing_charge
    result = EspagoClient::Connection::Result.new(status: 404, body: '', error: nil)
    response = EspagoClient::Response::ChargeRefund.new(result)

    refute_predicate response, :refund_executed?
    refute_predicate response, :refund_rejected?
    assert_predicate response, :charge_not_found?
  end

  #: -> void
  def test_404_is_a_missing_refund
    result = EspagoClient::Connection::Result.new(status: 404, body: '', error: nil)
    response = EspagoClient::Response::Refund.new(result)

    refute_predicate response, :refund_executed?
    refute_predicate response, :refund_rejected?
    assert_predicate response, :refund_not_found?
  end

  #: -> void
  def test_no_predicate_is_true_without_a_refund
    [
      EspagoClient::Connection::Result.new(status: 422, body: '{"errors":[{"code":"charge:not_refundable"}]}', error: nil),
      EspagoClient::Connection::Result.new(status: 503, body: '', error: nil),
      EspagoClient::Connection::Result.new(status: nil, body: nil, error: :timeout),
    ].each do |result|
      charge_refund = EspagoClient::Response::ChargeRefund.new(result)
      refund = EspagoClient::Response::Refund.new(result)

      refute_predicate charge_refund, :refund_executed?
      refute_predicate charge_refund, :refund_rejected?
      refute_predicate charge_refund, :charge_not_found?
      refute_predicate refund, :refund_executed?
      refute_predicate refund, :refund_rejected?
      refute_predicate refund, :refund_not_found?
    end
  end
end
