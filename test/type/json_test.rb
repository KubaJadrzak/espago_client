# typed: strict
# frozen_string_literal: true

require 'test_helper'

class JsonTypeTest < Minitest::Test
  Json = EspagoClient::Type::Json

  #: -> void
  def test_passes_a_hash_through_unchanged
    payload = { 'authMethod' => 'PAN_ONLY', 'expirationMonth' => 1 }

    assert_same payload, Json.cast(payload)
    assert_same payload, Json.as_json(payload)
    assert_same payload, Json.of_json(payload)
  end

  #: -> void
  def test_rejects_values_that_are_not_objects
    assert_raises(ArgumentError) { Json.cast('{}') }
    assert_raises(EspagoClient::ParseError) { Json.of_hash([1]) }
    assert_nil Json.of_hash(nil)
  end
end
