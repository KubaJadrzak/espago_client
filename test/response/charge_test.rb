# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ResponseChargeTest < Minitest::Test
  PREDICATES = %i[
    charge_executed?
    charge_new?
    charge_preauthorized?
    charge_authorized?
    charge_tds2_challenge?
    charge_tds_redirected?
    charge_dcc_decision?
    charge_blik_decision?
    charge_blik_redirected?
    charge_transfer_redirected?
    charge_rejected?
    charge_failed?
    charge_resigned?
    charge_discarded?
    charge_reversed?
    charge_refunded?
    charge_refund_executed?
    charge_refund_rejected?
    charge_success?
    charge_pending?
    charge_declined?
    charge_not_found?
  ].freeze

  #: -> void
  def test_every_state_has_exactly_its_own_predicate
    predicates = {
      'executed'            => :charge_executed?,
      'new'                 => :charge_new?,
      'preauthorized'       => :charge_preauthorized?,
      'authorized'          => :charge_authorized?,
      'tds2_challenge'      => :charge_tds2_challenge?,
      'tds_redirected'      => :charge_tds_redirected?,
      'dcc_decision'        => :charge_dcc_decision?,
      'blik_decision'       => :charge_blik_decision?,
      'blik_redirected'     => :charge_blik_redirected?,
      'transfer_redirected' => :charge_transfer_redirected?,
      'rejected'            => :charge_rejected?,
      'failed'              => :charge_failed?,
      'resigned'            => :charge_resigned?,
      'discarded'           => :charge_discarded?,
      'reversed'            => :charge_reversed?,
      'refunded'            => :charge_refunded?,
      'refund_executed'     => :charge_refund_executed?,
      'refund_rejected'     => :charge_refund_rejected?,
    }

    assert_equal EspagoClient::Model::Charge::STATES, predicates.keys

    predicates.each do |state, predicate|
      result = EspagoClient::Connection::Result.new(status: 201, body: JSON.generate(id: 'pay_1', state:), error: nil)
      response = EspagoClient::Response::Charge.new(result)

      assert_equal([predicate], predicates.values.select { |name| response.public_send(name) })
    end
  end

  #: -> void
  def test_every_state_is_in_exactly_one_group
    EspagoClient::Model::Charge::STATES.each do |state|
      result = EspagoClient::Connection::Result.new(status: 201, body: JSON.generate(id: 'pay_1', state:), error: nil)
      response = EspagoClient::Response::Charge.new(result)

      assert_equal 1, [response.charge_success?, response.charge_pending?, response.charge_declined?].count(true), state
    end
  end

  #: -> void
  def test_a_rejected_charge_is_a_succeeded_request
    result = EspagoClient::Connection::Result.new(status: 201, body: File.read('test/fixtures/charge_rejected.json'), error: nil)
    response = EspagoClient::Response::Charge.new(result)

    assert_predicate response, :request_succeeded?
    assert_equal(%i[charge_rejected? charge_declined?], PREDICATES.select { |predicate| response.public_send(predicate) })
  end

  #: -> void
  def test_an_executed_charge_is_a_success
    result = EspagoClient::Connection::Result.new(status: 201, body: File.read('test/fixtures/charge_completed.json'), error: nil)
    response = EspagoClient::Response::Charge.new(result)

    assert_equal(%i[charge_executed? charge_success?], PREDICATES.select { |predicate| response.public_send(predicate) })
  end

  #: -> void
  def test_a_preauthorized_charge_is_a_success_but_not_executed
    result = EspagoClient::Connection::Result.new(status: 201, body: File.read('test/fixtures/charge_preauthorized.json'), error: nil)
    response = EspagoClient::Response::Charge.new(result)

    assert_equal(%i[charge_preauthorized? charge_success?], PREDICATES.select { |predicate| response.public_send(predicate) })
  end

  #: -> void
  def test_an_unknown_state_matches_no_predicate
    result = EspagoClient::Connection::Result.new(status: 201, body: '{"id":"pay_1","state":"tds_prtcpt"}', error: nil)
    response = EspagoClient::Response::Charge.new(result)

    assert_predicate response, :request_succeeded?
    assert_empty(PREDICATES.select { |predicate| response.public_send(predicate) })
  end

  #: -> void
  def test_404_is_a_missing_charge
    result = EspagoClient::Connection::Result.new(status: 404, body: '', error: nil)
    response = EspagoClient::Response::Charge.new(result)

    assert_predicate response, :request_failed?
    assert_equal([:charge_not_found?], PREDICATES.select { |predicate| response.public_send(predicate) })
  end

  #: -> void
  def test_no_predicate_is_true_without_a_charge
    [
      EspagoClient::Connection::Result.new(status: 401, body: '{"error":"Invalid authentication credentials."}', error: nil),
      EspagoClient::Connection::Result.new(status: 503, body: '', error: nil),
      EspagoClient::Connection::Result.new(status: 201, body: 'not json', error: nil),
      EspagoClient::Connection::Result.new(status: nil, body: nil, error: :timeout),
    ].each do |result|
      response = EspagoClient::Response::Charge.new(result)

      assert_empty(PREDICATES.select { |predicate| response.public_send(predicate) })
    end
  end
end
