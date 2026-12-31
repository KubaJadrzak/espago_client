# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeTest < Minitest::Test
  Charge = EspagoClient::Model::Charge

  #: -> void
  def test_parses_a_card_charge
    charge = Charge.parse(File.read('test/fixtures/charge_new.json'))

    assert_equal 'pay_9d0SAMSnhzJWBgQo', charge.id
    assert_equal 'elavon', charge.channel
    assert_equal 'PLN', charge.currency
    assert_equal 'new', charge.state
    assert_equal 'cli_9d03IZ8198somaP4', charge.client
    assert_equal BigDecimal('10.00'), charge.amount
    assert_equal Time.at(1765830244), charge.created_at
    assert_equal 'https://sandbox.espago.com/secure_web_page/pay_9d0SAMSnhzJWBgQo', charge.redirect_url
    assert_equal 'tr_9d0eqTLjl', charge.transaction_id
    refute charge.tokenization_used
  end

  #: -> void
  def test_parses_the_card
    card = Charge.parse(File.read('test/fixtures/charge_new.json')).card #: as !nil

    assert_equal 'VI', card.company
    assert_equal '4242', card.last4
    assert_equal 2030, card.year
    assert_equal 1, card.month
    assert_equal 'Jan', card.first_name
    assert_equal 'Kowalski', card.last_name
    assert_equal 'cid_9cfZYuzBVOb9GNMr', card.card_identifier
    assert_nil card.authorized
    assert_equal Time.at(1765830150), card.created_at
  end

  #: -> void
  def test_parses_an_apple_pay_charge
    charge = Charge.parse(File.read('test/fixtures/charge_executed_apple_pay.json'))
    application = charge.apple_pay_application #: as !nil

    assert_predicate charge, :executed?
    assert charge.reversable
    assert_equal 'VI', application.company
    assert_equal '0006', application.pan_last4
    assert_equal 2027, application.exp_year
    assert_equal 1, application.exp_month
    assert_nil charge.card
  end

  #: -> void
  def test_parses_init_and_refund_fields
    initialized = Charge.parse(File.read('test/fixtures/charge_init.json'))
    refunded = Charge.parse(File.read('test/fixtures/charge_refunded.json'))

    assert_equal '0728fb72-db08-4288-9e77-c30400e868bb', initialized.payment_token
    assert_equal BigDecimal('39.99'), refunded.refunded_amount
  end

  #: -> void
  def test_reads_the_refunded_amount_under_both_names
    fetched = File.read('test/fixtures/charge_get_refunded.json')
    refunded = File.read('test/fixtures/charge_refunded_partially.json')

    assert_includes fetched, '"refund_amount"'
    assert_equal BigDecimal('4.00'), Charge.parse(fetched).refunded_amount
    assert_includes refunded, '"refunded_amount"'
    assert_equal BigDecimal('1.00'), Charge.parse(refunded).refunded_amount
  end

  #: -> void
  def test_reads_the_refunded_amount_of_a_listed_charge
    list = EspagoClient::Model::ChargeList.parse(%({"count":1,"charges":[#{File.read('test/fixtures/charge_get_refunded.json')}]}))
    charges = list.charges #: as !nil

    assert_equal [BigDecimal('4.00')], charges.map(&:refunded_amount)
  end

  #: -> void
  def test_parses_dcc_decision_information
    charge = Charge.parse(<<~JSON)
      {"id":"pay_1","state":"dcc_decision","dcc_decision_information":{"cardholder_currency_name":"HKD","cardholder_amount":"80.47","conversion_rate":"7.8455","mark_up_percentage":"3.5","redirect_url":"https://sandbox.espago.com/dcc/pay_1"}}
    JSON
    dcc = charge.dcc_decision_information #: as !nil

    assert_predicate charge, :dcc_decision?
    assert_equal 'HKD', dcc.cardholder_currency_name
    assert_equal BigDecimal('80.47'), dcc.cardholder_amount
    assert_equal '7.8455', dcc.conversion_rate
    assert_equal '3.5', dcc.mark_up_percentage
    assert_equal 'https://sandbox.espago.com/dcc/pay_1', dcc.redirect_url
  end

  #: -> void
  def test_ignores_fields_it_does_not_model
    charge = Charge.parse('{"id":"pay_1","state":"new","something_new":{"a":1}}')

    assert_equal 'pay_1', charge.id
  end

  #: -> void
  def test_unparseable_bodies_raise_parse_error
    ['not json', '[]', '{"amount":"ten"}', '{"created_at":"yesterday"}'].each do |raw_body|
      assert_raises(EspagoClient::ParseError) { Charge.parse(raw_body) }
    end
  end

  #: -> void
  def test_every_state_has_exactly_its_own_predicate
    predicates = {
      'executed'            => :executed?,
      'new'                 => :new?,
      'preauthorized'       => :preauthorized?,
      'authorized'          => :authorized?,
      'tds2_challenge'      => :tds2_challenge?,
      'tds_redirected'      => :tds_redirected?,
      'dcc_decision'        => :dcc_decision?,
      'blik_decision'       => :blik_decision?,
      'blik_redirected'     => :blik_redirected?,
      'transfer_redirected' => :transfer_redirected?,
      'rejected'            => :rejected?,
      'failed'              => :failed?,
      'resigned'            => :resigned?,
      'discarded'           => :discarded?,
      'reversed'            => :reversed?,
      'refunded'            => :refunded?,
      'refund_executed'     => :refund_executed?,
      'refund_rejected'     => :refund_rejected?,
    }

    assert_equal Charge::STATES, predicates.keys

    predicates.each do |state, predicate|
      charge = Charge.new(state:)

      assert_equal([predicate], predicates.values.select { |name| charge.public_send(name) })
    end
  end

  #: -> void
  def test_group_predicates
    success = %w[executed preauthorized authorized reversed refunded refund_executed]
    pending = %w[new tds2_challenge tds_redirected dcc_decision blik_decision blik_redirected transfer_redirected]
    declined = %w[rejected failed resigned discarded refund_rejected]

    assert_equal(success, Charge::STATES.select { |state| Charge.new(state:).success? })
    assert_equal(pending, Charge::STATES.select { |state| Charge.new(state:).pending? })
    assert_equal(declined, Charge::STATES.select { |state| Charge.new(state:).declined? })
  end

  #: -> void
  def test_every_state_is_in_exactly_one_group
    Charge::STATES.each do |state|
      charge = Charge.new(state:)

      assert_equal 1, [charge.success?, charge.pending?, charge.declined?].count(true), state
    end
  end

  #: -> void
  def test_unknown_state_still_parses_and_every_predicate_is_false
    charge = Charge.parse('{"id":"pay_1","state":"tds_prtcpt"}')

    assert_equal 'tds_prtcpt', charge.state
    refute_predicate charge, :executed?
    refute_predicate charge, :new?
    refute_predicate charge, :preauthorized?
    refute_predicate charge, :authorized?
    refute_predicate charge, :tds2_challenge?
    refute_predicate charge, :tds_redirected?
    refute_predicate charge, :dcc_decision?
    refute_predicate charge, :blik_decision?
    refute_predicate charge, :blik_redirected?
    refute_predicate charge, :transfer_redirected?
    refute_predicate charge, :rejected?
    refute_predicate charge, :failed?
    refute_predicate charge, :resigned?
    refute_predicate charge, :discarded?
    refute_predicate charge, :reversed?
    refute_predicate charge, :refunded?
    refute_predicate charge, :refund_executed?
    refute_predicate charge, :refund_rejected?
    refute_predicate charge, :success?
    refute_predicate charge, :pending?
    refute_predicate charge, :declined?
  end
end
