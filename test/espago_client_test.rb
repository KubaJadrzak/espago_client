# typed: strict
# frozen_string_literal: true

require 'test_helper'

class EspagoClientTest < Minitest::Test
  #: -> void
  def test_version_is_semantic
    assert_match(/\A\d+\.\d+\.\d+\z/, EspagoClient::VERSION)
  end

  #: -> void
  def test_parse_error_is_an_espago_client_error
    assert_operator EspagoClient::ParseError, :<, EspagoClient::Error
  end
end
