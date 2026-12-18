# typed: true
# frozen_string_literal: true

require 'test_helper'

class ResponseClientTest < Minitest::Test
  include TestSupport

  PREDICATES = %i[card_authorized? card_authorization_failed? client_not_found?].freeze

  def build(**result)
    EspagoClient::Response::Client.new(build_result(**result))
  end

  def test_tells_whether_the_card_is_authorized
    { true => [:card_authorized?], false => [:card_authorization_failed?], nil => [] }.each do |authorized, expected|
      response = build(status: 200, body: JSON.generate(id: 'cli_1', card: { authorized: }))

      assert_equal expected, true_predicates(response, PREDICATES)
    end
  end

  def test_a_failed_authorization_is_a_succeeded_request
    response = build(status: 201, body: fixture('client_authorize_failed'))

    assert_predicate response, :request_succeeded?
    assert_equal [:card_authorization_failed?], true_predicates(response, PREDICATES)
  end

  def test_a_client_without_a_card_has_no_authorization
    assert_empty true_predicates(build(status: 200, body: '{"id":"cli_1"}'), PREDICATES)
  end

  def test_404_is_a_missing_client
    assert_equal [:client_not_found?], true_predicates(build(status: 404, body: ''), PREDICATES)
  end

  def test_no_predicate_is_true_without_a_client
    [{ status: 403, body: '' }, { status: 503, body: '' }, { error: :timeout }].each do |result|
      assert_empty true_predicates(build(**result), PREDICATES)
    end
  end
end
