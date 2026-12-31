# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ResponseNamedOutcomeTest < Minitest::Test
  #: -> void
  def test_only_a_2xx_creates_the_client
    created = EspagoClient::Connection::Result.new(status: 201, body: File.read('test/fixtures/client.json'), error: nil)
    refused = EspagoClient::Connection::Result.new(status: 422, body: '', error: nil)
    timeout = EspagoClient::Connection::Result.new(status: nil, body: nil, error: :timeout)

    assert_predicate EspagoClient::Request::Client::Create::Response.new(created), :client_created?
    refute_predicate EspagoClient::Request::Client::Create::Response.new(refused), :client_created?
    refute_predicate EspagoClient::Request::Client::Create::Response.new(timeout), :client_created?
  end

  #: -> void
  def test_only_a_2xx_updates_the_client
    updated = EspagoClient::Connection::Result.new(status: 200, body: File.read('test/fixtures/client.json'), error: nil)
    refused = EspagoClient::Connection::Result.new(status: 422, body: '', error: nil)
    timeout = EspagoClient::Connection::Result.new(status: nil, body: nil, error: :timeout)

    assert_predicate EspagoClient::Request::Client::Update::Response.new(updated), :client_updated?
    refute_predicate EspagoClient::Request::Client::Update::Response.new(refused), :client_updated?
    refute_predicate EspagoClient::Request::Client::Update::Response.new(timeout), :client_updated?
  end

  #: -> void
  def test_only_a_2xx_checks_the_clients_card
    checked = EspagoClient::Connection::Result.new(status: 200, body: File.read('test/fixtures/client.json'), error: nil)
    refused = EspagoClient::Connection::Result.new(status: 422, body: '', error: nil)
    timeout = EspagoClient::Connection::Result.new(status: nil, body: nil, error: :timeout)

    assert_predicate EspagoClient::Request::Client::CheckCard::Response.new(checked), :card_checked?
    refute_predicate EspagoClient::Request::Client::CheckCard::Response.new(refused), :card_checked?
    refute_predicate EspagoClient::Request::Client::CheckCard::Response.new(timeout), :card_checked?
  end

  #: -> void
  def test_only_a_2xx_creates_the_card_page
    created = EspagoClient::Connection::Result.new(status: 200, body: File.read('test/fixtures/client_card_page.json'), error: nil)
    refused = EspagoClient::Connection::Result.new(status: 422, body: '', error: nil)
    timeout = EspagoClient::Connection::Result.new(status: nil, body: nil, error: :timeout)

    assert_predicate EspagoClient::Request::Client::CreateCardPage::Response.new(created), :card_page_created?
    refute_predicate EspagoClient::Request::Client::CreateCardPage::Response.new(refused), :card_page_created?
    refute_predicate EspagoClient::Request::Client::CreateCardPage::Response.new(timeout), :card_page_created?
  end

  #: -> void
  def test_only_a_2xx_checks_the_tokens_card
    checked = EspagoClient::Connection::Result.new(status: 200, body: File.read('test/fixtures/token.json'), error: nil)
    refused = EspagoClient::Connection::Result.new(status: 422, body: '', error: nil)
    timeout = EspagoClient::Connection::Result.new(status: nil, body: nil, error: :timeout)

    assert_predicate EspagoClient::Request::Token::CheckCard::Response.new(checked), :card_checked?
    refute_predicate EspagoClient::Request::Token::CheckCard::Response.new(refused), :card_checked?
    refute_predicate EspagoClient::Request::Token::CheckCard::Response.new(timeout), :card_checked?
  end

  #: -> void
  def test_a_deleted_client
    result = EspagoClient::Connection::Result.new(status: 204, body: '', error: nil)
    response = EspagoClient::Request::Client::Delete::Response.new(result)

    assert_predicate response, :client_deleted?
    refute_predicate response, :client_not_found?
  end

  #: -> void
  def test_a_client_to_delete_that_does_not_exist
    result = EspagoClient::Connection::Result.new(status: 404, body: '', error: nil)
    response = EspagoClient::Request::Client::Delete::Response.new(result)

    refute_predicate response, :client_deleted?
    assert_predicate response, :client_not_found?
  end

  #: -> void
  def test_a_passed_connection_test
    result = EspagoClient::Connection::Result.new(status: 200, body: File.read('test/fixtures/connection_test_passed.json'), error: nil)
    response = EspagoClient::Request::TestConnection::Response.new(result)

    assert_predicate response, :connection_test_passed?
    refute_predicate response, :connection_test_failed?
  end

  #: -> void
  def test_a_failed_connection_test
    result = EspagoClient::Connection::Result.new(status: 200, body: File.read('test/fixtures/connection_test_failed.json'), error: nil)
    response = EspagoClient::Request::TestConnection::Response.new(result)

    refute_predicate response, :connection_test_passed?
    assert_predicate response, :connection_test_failed?
  end

  #: -> void
  def test_a_connection_test_that_got_no_reply
    result = EspagoClient::Connection::Result.new(status: nil, body: nil, error: :timeout)
    response = EspagoClient::Request::TestConnection::Response.new(result)

    refute_predicate response, :connection_test_passed?
    refute_predicate response, :connection_test_failed?
  end
end
