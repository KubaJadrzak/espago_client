# typed: strict
# frozen_string_literal: true

require 'test_helper'

class EpochTimeTest < Minitest::Test
  EpochTime = EspagoClient::Type::EpochTime

  #: -> void
  def test_parses_unix_seconds
    assert_equal Time.at(1765830244), EpochTime.of_json(1765830244)
    assert_equal Time.at(1765830244), EpochTime.of_hash(1765830244)
    assert_nil EpochTime.of_hash(nil)
  end

  #: -> void
  def test_writes_unix_seconds
    assert_equal 1765830244, EpochTime.as_json(Time.at(1765830244))
    assert_equal 1765830244, EpochTime.as_hash(Time.at(1765830244))
  end

  #: -> void
  def test_casts_setter_values
    time = Time.at(1765830244)

    assert_same time, EpochTime.cast(time)
    assert_equal time, EpochTime.cast(1765830244)
    assert_nil EpochTime.cast(nil)
  end

  #: -> void
  def test_setter_values_that_are_not_times_raise_an_argument_error
    ['1765830244', '2026-12-16T10:00:00Z', 1.5].each do |value|
      assert_raises(ArgumentError) { EpochTime.cast(value) }
    end
  end

  #: -> void
  def test_other_values_raise_parse_error
    ['1765830244', '2026-12-16T10:00:00Z', 1.5].each do |value|
      assert_raises(EspagoClient::ParseError) { EpochTime.of_hash(value) }
    end
  end
end
