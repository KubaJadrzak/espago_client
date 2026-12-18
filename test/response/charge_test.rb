# typed: true
# frozen_string_literal: true

require 'test_helper'

class ResponseChargeTest < Minitest::Test
  include TestSupport

  STATES = EspagoClient::Model::Charge::STATES
  STATE_PREDICATES = STATES.map { |state| :"charge_#{state}?" }
                           .freeze
  GROUP_PREDICATES = %i[charge_success? charge_pending? charge_declined?].freeze
  PREDICATES = [*STATE_PREDICATES, *GROUP_PREDICATES, :charge_not_found?].freeze

  def build(**result)
    EspagoClient::Response::Charge.new(build_result(**result))
  end

  def in_state(state)
    build(status: 201, body: JSON.generate(id: 'pay_1', state:))
  end

  def test_every_state_has_exactly_its_own_predicate
    STATES.each do |state|
      assert_equal [:"charge_#{state}?"], true_predicates(in_state(state), STATE_PREDICATES)
    end
  end

  def test_every_state_is_in_exactly_one_group
    STATES.each do |state|
      assert_equal 1, true_predicates(in_state(state), GROUP_PREDICATES).size, state
    end
  end

  def test_a_rejected_charge_is_a_succeeded_request
    response = build(status: 201, body: fixture('charge_rejected'))

    assert_predicate response, :request_succeeded?
    assert_equal %i[charge_rejected? charge_declined?], true_predicates(response, PREDICATES)
  end

  def test_an_executed_charge_is_a_success
    response = build(status: 201, body: fixture('charge_completed'))

    assert_equal %i[charge_executed? charge_success?], true_predicates(response, PREDICATES)
  end

  def test_a_preauthorized_charge_is_a_success_but_not_executed
    response = build(status: 201, body: fixture('charge_preauthorized'))

    assert_equal %i[charge_preauthorized? charge_success?], true_predicates(response, PREDICATES)
  end

  def test_an_unknown_state_matches_no_predicate
    response = in_state('tds_prtcpt')

    assert_predicate response, :request_succeeded?
    assert_empty true_predicates(response, PREDICATES)
  end

  def test_404_is_a_missing_charge
    response = build(status: 404, body: '')

    assert_predicate response, :request_failed?
    assert_equal [:charge_not_found?], true_predicates(response, PREDICATES)
  end

  def test_no_predicate_is_true_without_a_charge
    [{ status: 401, body: '{"error":"Invalid authentication credentials."}' }, { status: 503, body: '' }, { status: 201, body: 'not json' }, { error: :timeout }].each do |result|
      assert_empty true_predicates(build(**result), PREDICATES)
    end
  end
end
