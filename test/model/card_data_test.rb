# typed: strict
# frozen_string_literal: true

require 'test_helper'
require 'pp'

class CardDataTest < Minitest::Test
  #: -> void
  def test_inspect_masks_the_number_and_leaves_out_the_cvv
    card = EspagoClient::Model::CardData.new(
      first_name: 'John', last_name: 'Doe', number: '4012000000020006', verification_value: '987', year: 2031, month: 1,
    )

    shown = card.inspect

    assert_includes shown, 'number="************0006"'
    refute_includes shown, '4012000000020006'
    refute_includes shown, '987'
  end

  #: -> void
  def test_pretty_print_masks_the_number_and_leaves_out_the_cvv
    card = EspagoClient::Model::CardData.new(
      first_name: 'John', last_name: 'Doe', number: '4012000000020006', verification_value: '987', year: 2031, month: 1,
    )

    shown = card.pretty_inspect

    assert_includes shown, 'number="************0006"'
    refute_includes shown, '4012000000020006'
    refute_includes shown, '987'
  end

  #: -> void
  def test_a_body_holding_the_card_does_not_show_it_when_inspected
    card = EspagoClient::Model::CardData.new(
      first_name: 'John', last_name: 'Doe', number: '4012000000020006', verification_value: '987', year: 2031, month: 1,
    )

    shown = EspagoClient::Request::Refund::CreateWithoutCharge::Body.new(card:).inspect

    refute_includes shown, '4012000000020006'
    refute_includes shown, '987'
  end
end
