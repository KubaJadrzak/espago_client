# typed: true
# frozen_string_literal: true

require 'test_helper'

class BackRequestTest < Minitest::Test
  include TestSupport

  def test_parses_the_charge_and_keeps_the_raw_body
    raw_body = fixture('charge_executed_apple_pay')

    back_request = EspagoClient::BackRequest.new(raw_body)

    assert_instance_of EspagoClient::Model::Charge, back_request.body
    assert_predicate back_request.body, :executed?
    assert_same raw_body, back_request.raw_body
  end

  def test_tells_what_happened_to_the_charge
    executed = EspagoClient::BackRequest.new(fixture('charge_executed_apple_pay'))
    rejected = EspagoClient::BackRequest.new(fixture('charge_rejected'))

    assert_predicate executed, :charge_executed?
    assert_predicate executed, :charge_success?
    assert_predicate rejected, :charge_rejected?
    assert_predicate rejected, :charge_declined?
    refute_predicate rejected, :charge_success?
  end

  def test_matches_the_response_interface
    %i[body raw_body].each do |name|
      assert_includes EspagoClient::BackRequest.public_instance_methods, name
      assert_includes EspagoClient::Response.public_instance_methods, name
    end
  end

  def test_malformed_body_raises_parse_error
    ['', 'not json', '"a string"', '{"created_at":"yesterday"}'].each do |raw_body|
      error = assert_raises(EspagoClient::ParseError) { EspagoClient::BackRequest.new(raw_body) }

      assert_kind_of EspagoClient::Error, error
    end
  end
end
