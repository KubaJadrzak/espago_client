# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeTest < Minitest::Test
  include TestSupport

  Charge = EspagoClient::Model::Charge

  def charge_in(state)
    Charge.build { |c| c.state = state }
  end

  def test_parses_a_card_charge
    charge = Charge.parse(fixture('charge_new'))

    assert_equal %w[pay_9d0SAMSnhzJWBgQo elavon PLN new cli_9d03IZ8198somaP4], [charge.id, charge.channel, charge.currency, charge.state, charge.client]
    assert_equal BigDecimal('10.00'), charge.amount
    assert_equal Time.at(1765830244), charge.created_at
    assert_equal 'https://sandbox.espago.com/secure_web_page/pay_9d0SAMSnhzJWBgQo', charge.redirect_url
    assert_equal 'tr_9d0eqTLjl', charge.transaction_id
    refute charge.tokenization_used
  end

  def test_parses_the_card
    card = Charge.parse(fixture('charge_new')).card #: as !nil

    assert_equal ['VI', '4242', 2030, 1, 'Jan', 'Kowalski', 'cid_9cfZYuzBVOb9GNMr'], [card.company, card.last4, card.year, card.month, card.first_name, card.last_name, card.card_identifier]
    assert_nil card.authorized
    assert_equal Time.at(1765830150), card.created_at
  end

  def test_parses_an_apple_pay_charge
    charge = Charge.parse(fixture('charge_executed_apple_pay'))
    application = charge.apple_pay_application #: as !nil

    assert_predicate charge, :executed?
    assert charge.reversable
    assert_equal ['VI', '0006', 2027, 1], [application.company, application.pan_last4, application.exp_year, application.exp_month]
    assert_nil charge.card
  end

  def test_parses_init_and_refund_fields
    assert_equal '0728fb72-db08-4288-9e77-c30400e868bb', Charge.parse(fixture('charge_init')).payment_token
    assert_equal BigDecimal('39.99'), Charge.parse(fixture('charge_refunded')).refunded_amount
  end

  def test_reads_the_refunded_amount_under_both_names
    raw_body = fixture('charge_get_refunded')

    assert_includes raw_body, '"refund_amount"'
    assert_equal BigDecimal('4.00'), Charge.parse(raw_body).refunded_amount
    assert_equal BigDecimal('1.00'), Charge.parse(fixture('charge_refunded_partially')).refunded_amount
  end

  def test_reads_the_refunded_amount_of_a_listed_charge
    list = EspagoClient::Model::ChargeList.parse(%({"count":1,"charges":[#{fixture('charge_get_refunded')}]}))

    assert_equal([BigDecimal('4.00')], (list.charges || []).map(&:refunded_amount))
  end

  def test_parses_dcc_decision_information
    charge = Charge.parse(<<~JSON)
      {"id":"pay_1","state":"dcc_decision","dcc_decision_information":{"cardholder_currency_name":"HKD","cardholder_amount":"80.47","conversion_rate":"7.8455","mark_up_percentage":"3.5","redirect_url":"https://sandbox.espago.com/dcc/pay_1"}}
    JSON
    dcc = charge.dcc_decision_information #: as !nil

    assert_predicate charge, :dcc_decision?
    assert_equal ['HKD', BigDecimal('80.47'), '7.8455', '3.5', 'https://sandbox.espago.com/dcc/pay_1'], [dcc.cardholder_currency_name, dcc.cardholder_amount, dcc.conversion_rate, dcc.mark_up_percentage, dcc.redirect_url]
  end

  def test_ignores_fields_it_does_not_model
    charge = Charge.parse('{"id":"pay_1","state":"new","something_new":{"a":1}}')

    assert_equal 'pay_1', charge.id
  end

  def test_unparseable_bodies_raise_parse_error
    ['not json', '[]', '{"amount":"ten"}', '{"created_at":"yesterday"}'].each do |raw_body|
      assert_raises(EspagoClient::ParseError) { Charge.parse(raw_body) }
    end
  end

  def test_every_state_has_exactly_its_own_predicate
    Charge::STATES.each do |state|
      charge = charge_in(state)
      true_predicates = Charge::STATES.select { |other| charge.public_send(:"#{other}?") }

      assert_equal [state], true_predicates
    end
  end

  def test_group_predicates
    pending = %w[new tds2_challenge tds_redirected dcc_decision blik_decision blik_redirected transfer_redirected]
    declined = %w[rejected failed resigned discarded refund_rejected]
    success = %w[executed preauthorized authorized reversed refunded refund_executed]

    assert_equal(pending, Charge::STATES.select { |state| charge_in(state).pending? })
    assert_equal(declined, Charge::STATES.select { |state| charge_in(state).declined? })
    assert_equal(success, Charge::STATES.select { |state| charge_in(state).success? })
  end

  def test_every_state_is_in_exactly_one_group
    Charge::STATES.each do |state|
      charge = charge_in(state)

      assert_equal 1, [charge.success?, charge.pending?, charge.declined?].count(true), state
    end
  end

  def test_unknown_state_still_parses_and_every_predicate_is_false
    charge = Charge.parse('{"id":"pay_1","state":"tds_prtcpt"}')

    assert_equal 'tds_prtcpt', charge.state
    assert(Charge::STATES.none? { |state| charge.public_send(:"#{state}?") })
    refute_predicate charge, :success?
    refute_predicate charge, :pending?
    refute_predicate charge, :declined?
  end
end
