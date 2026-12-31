# typed: strict
# frozen_string_literal: true

require 'test_helper'

class AmountTest < Minitest::Test
  Amount = EspagoClient::Type::Amount

  #: -> void
  def test_writes_at_least_two_decimals
    assert_equal '10.50', Amount.as_json(BigDecimal('10.5'))
    assert_equal '10.00', Amount.as_json(BigDecimal('10'))
    assert_equal '0.05', Amount.as_json(BigDecimal('0.05'))
    assert_equal '1234567.89', Amount.as_json(BigDecimal('1234567.89'))
  end

  #: -> void
  def test_never_rounds
    assert_equal '49.999', Amount.as_json(BigDecimal('49.999'))
  end

  #: -> void
  def test_hash_output_matches_json
    assert_equal '10.50', Amount.as_hash(BigDecimal('10.5'))
  end

  #: -> void
  def test_casts_setter_values_to_big_decimal
    assert_equal BigDecimal('49.99'), Amount.cast('49.99')
    assert_equal BigDecimal('10'), Amount.cast(10)
    assert_equal BigDecimal('10.1'), Amount.cast(10.1)
    assert_nil Amount.cast(nil)
  end

  #: -> void
  def test_setter_values_that_are_not_amounts_raise_an_argument_error
    ['abc', '', true, {}].each do |value|
      assert_raises(ArgumentError) { Amount.cast(value) }
    end
  end

  #: -> void
  def test_parses_strings_and_numbers_from_espago
    assert_equal BigDecimal('10.00'), Amount.of_json('10.00')
    assert_equal BigDecimal('10.5'), Amount.of_hash(10.5)
    assert_equal BigDecimal('10'), Amount.of_hash(10)
    assert_nil Amount.of_hash(nil)
  end

  #: -> void
  def test_unparseable_values_raise_parse_error
    ['abc', '', true, {}].each do |value|
      assert_raises(EspagoClient::ParseError) { Amount.of_hash(value) }
    end
  end
end
