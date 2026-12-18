# typed: true
# frozen_string_literal: true

require 'test_helper'

class ResponseNamedOutcomeTest < Minitest::Test
  include TestSupport

  Request = EspagoClient::Request

  def assert_named_outcome(response_class, predicate, name)
    assert_predicate response_class.new(build_result(status: 200, body: fixture(name))), predicate
    refute_predicate response_class.new(build_result(status: 422, body: '')), predicate
    refute_predicate response_class.new(build_result(error: :timeout)), predicate
  end

  def test_only_a_2xx_means_it_was_done
    assert_named_outcome Request::Client::Create::Response, :client_created?, 'client'
    assert_named_outcome Request::Client::Update::Response, :client_updated?, 'client'
    assert_named_outcome Request::Client::CheckCard::Response, :card_checked?, 'client'
    assert_named_outcome Request::Client::CreateCardPage::Response, :card_page_created?, 'client_card_page'
    assert_named_outcome Request::Token::CheckCard::Response, :card_checked?, 'token'
  end

  def test_a_deleted_client
    deleted = Request::Client::Delete::Response.new(build_result(status: 204, body: ''))
    missing = Request::Client::Delete::Response.new(build_result(status: 404, body: ''))
    predicates = %i[client_deleted? client_not_found?]

    assert_equal [:client_deleted?], true_predicates(deleted, predicates)
    assert_equal [:client_not_found?], true_predicates(missing, predicates)
  end

  def test_the_connection_test
    predicates = %i[connection_test_passed? connection_test_failed?]
    build = ->(**result) { Request::TestConnection::Response.new(build_result(**result)) }

    assert_equal [:connection_test_passed?], true_predicates(build.call(status: 200, body: fixture('connection_test_passed')), predicates)
    assert_equal [:connection_test_failed?], true_predicates(build.call(status: 200, body: fixture('connection_test_failed')), predicates)
    assert_empty true_predicates(build.call(error: :timeout), predicates)
  end
end
