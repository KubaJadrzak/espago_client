# typed: strict
# frozen_string_literal: true

require 'test_helper'

class CardPayloadTypeTest < Minitest::Test
  CardPayload = EspagoClient::Type::CardPayload
  CardData = EspagoClient::Model::CardData

  #: -> void
  def test_passes_a_token_through_unchanged
    assert_same 'cc_1', CardPayload.cast('cc_1')
    assert_same 'cc_1', CardPayload.as_json('cc_1')
    assert_same 'cc_1', CardPayload.of_json('cc_1')
  end

  #: -> void
  def test_writes_card_data_as_an_object
    card = CardData.new(first_name: 'John', last_name: 'Doe', number: '4012000000020006', verification_value: '123', year: 2031, month: 1)

    assert_same card, CardPayload.cast(card)
    assert_equal(
      { 'first_name' => 'John', 'last_name' => 'Doe', 'number' => '4012000000020006', 'verification_value' => '123', 'year' => 2031, 'month' => 1 },
      CardPayload.as_json(card),
    )
  end

  #: -> void
  def test_reads_an_object_as_card_data
    card = CardPayload.of_hash({ 'number' => '4012000000020006', 'year' => 2031, 'month' => 1 }) #: as CardData

    assert_instance_of CardData, card
    assert_equal '4012000000020006', card.number
  end

  #: -> void
  def test_passes_nil_through
    assert_nil CardPayload.cast(nil)
    assert_nil CardPayload.of_hash(nil)
    assert_nil CardPayload.as_json(nil)
  end

  #: -> void
  def test_rejects_values_that_are_neither_tokens_nor_cards
    assert_raises(ArgumentError) { CardPayload.cast({ 'number' => '4012000000020006' }) }
    assert_raises(EspagoClient::ParseError) { CardPayload.of_hash([1]) }
  end
end
