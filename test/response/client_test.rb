# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ResponseClientTest < Minitest::Test
  #: -> void
  def test_an_authorized_card
    result = EspagoClient::Connection::Result.new(status: 200, body: '{"id":"cli_1","card":{"authorized":true}}', error: nil)
    response = EspagoClient::Response::Client.new(result)

    assert_predicate response, :card_authorized?
    refute_predicate response, :card_authorization_failed?
    refute_predicate response, :client_not_found?
  end

  #: -> void
  def test_a_card_that_failed_authorization
    result = EspagoClient::Connection::Result.new(status: 200, body: '{"id":"cli_1","card":{"authorized":false}}', error: nil)
    response = EspagoClient::Response::Client.new(result)

    refute_predicate response, :card_authorized?
    assert_predicate response, :card_authorization_failed?
    refute_predicate response, :client_not_found?
  end

  #: -> void
  def test_a_card_that_was_not_authorized_yet
    result = EspagoClient::Connection::Result.new(status: 200, body: '{"id":"cli_1","card":{"authorized":null}}', error: nil)
    response = EspagoClient::Response::Client.new(result)

    refute_predicate response, :card_authorized?
    refute_predicate response, :card_authorization_failed?
    refute_predicate response, :client_not_found?
  end

  #: -> void
  def test_a_failed_authorization_is_a_succeeded_request
    result = EspagoClient::Connection::Result.new(status: 201, body: File.read('test/fixtures/client_authorize_failed.json'), error: nil)
    response = EspagoClient::Response::Client.new(result)

    assert_predicate response, :request_succeeded?
    refute_predicate response, :card_authorized?
    assert_predicate response, :card_authorization_failed?
    refute_predicate response, :client_not_found?
  end

  #: -> void
  def test_a_client_without_a_card_has_no_authorization
    result = EspagoClient::Connection::Result.new(status: 200, body: '{"id":"cli_1"}', error: nil)
    response = EspagoClient::Response::Client.new(result)

    refute_predicate response, :card_authorized?
    refute_predicate response, :card_authorization_failed?
    refute_predicate response, :client_not_found?
  end

  #: -> void
  def test_404_is_a_missing_client
    result = EspagoClient::Connection::Result.new(status: 404, body: '', error: nil)
    response = EspagoClient::Response::Client.new(result)

    refute_predicate response, :card_authorized?
    refute_predicate response, :card_authorization_failed?
    assert_predicate response, :client_not_found?
  end

  #: -> void
  def test_no_predicate_is_true_without_a_client
    [
      EspagoClient::Connection::Result.new(status: 403, body: '', error: nil),
      EspagoClient::Connection::Result.new(status: 503, body: '', error: nil),
      EspagoClient::Connection::Result.new(status: nil, body: nil, error: :timeout),
    ].each do |result|
      response = EspagoClient::Response::Client.new(result)

      refute_predicate response, :card_authorized?
      refute_predicate response, :card_authorization_failed?
      refute_predicate response, :client_not_found?
    end
  end
end
