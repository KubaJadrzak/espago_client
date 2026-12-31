# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ClientReferenceTypeTest < Minitest::Test
  ClientReference = EspagoClient::Type::ClientReference
  ClientDetails = EspagoClient::Model::ClientDetails

  #: -> void
  def test_passes_a_client_id_through_unchanged
    assert_same 'cli_1', ClientReference.cast('cli_1')
    assert_same 'cli_1', ClientReference.as_json('cli_1')
    assert_same 'cli_1', ClientReference.of_json('cli_1')
  end

  #: -> void
  def test_reads_and_writes_client_details_as_an_object
    details = ClientReference.of_hash({ 'description' => 'customer 1' }) #: as ClientDetails

    assert_instance_of ClientDetails, details
    assert_same details, ClientReference.cast(details)
    assert_equal({ 'description' => 'customer 1' }, ClientReference.as_json(details))
  end

  #: -> void
  def test_passes_nil_through
    assert_nil ClientReference.cast(nil)
    assert_nil ClientReference.of_hash(nil)
    assert_nil ClientReference.as_json(nil)
  end

  #: -> void
  def test_rejects_values_that_are_neither_ids_nor_details
    assert_raises(ArgumentError) { ClientReference.cast({ 'description' => 'customer 1' }) }
    assert_raises(EspagoClient::ParseError) { ClientReference.of_hash(1) }
  end
end
