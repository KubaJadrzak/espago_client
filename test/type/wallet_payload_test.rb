# typed: strict
# frozen_string_literal: true

require 'test_helper'

class WalletPayloadTypeTest < Minitest::Test
  WalletPayload = EspagoClient::Type::WalletPayload

  #: -> void
  def test_passes_an_encoded_token_through_unchanged
    token = 'eyJkYXRhIjoiM25uTHowdDdQ'

    assert_same token, WalletPayload.cast(token)
    assert_same token, WalletPayload.as_json(token)
    assert_same token, WalletPayload.of_json(token)
  end

  #: -> void
  def test_passes_a_decrypted_payload_through_unchanged
    payload = { 'authMethod' => 'PAN_ONLY', 'expirationMonth' => 1 }

    assert_same payload, WalletPayload.cast(payload)
    assert_same payload, WalletPayload.as_json(payload)
    assert_same payload, WalletPayload.of_json(payload)
  end

  #: -> void
  def test_rejects_values_that_are_neither_tokens_nor_objects
    assert_raises(ArgumentError) { WalletPayload.cast(1) }
    assert_raises(EspagoClient::ParseError) { WalletPayload.of_hash([1]) }
    assert_nil WalletPayload.of_hash(nil)
  end
end
