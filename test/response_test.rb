# typed: true
# frozen_string_literal: true

require 'test_helper'

class ResponseTest < Minitest::Test
  PARSE_OBJECT = ->(raw) { EspagoClient::Json.parse_object(raw) }
  NO_BODY = ->(_raw) {}

  def build(status: nil, body: nil, error: nil, parse_body: PARSE_OBJECT)
    EspagoClient::Response.new(EspagoClient::Connection::Result.new(status:, body:, error:), parse_body)
  end

  def assert_outcome(response, outcome)
    outcomes = { succeeded: response.request_succeeded?, failed: response.request_failed?, uncertain: response.request_uncertain? }

    assert_equal(outcome, outcomes.filter_map { |name, value| name if value })
  end

  def test_2xx_succeeds_with_parsed_body
    response = build(status: 201, body: '{"id":"pay_1"}')

    assert_outcome response, [:succeeded]
    assert_equal({ 'id' => 'pay_1' }, response.body)
    assert_empty response.api_errors
    assert_nil response.http_error
    assert_equal 201, response.http_status
    assert_equal '{"id":"pay_1"}', response.raw_body
  end

  def test_204_without_expected_body_succeeds
    response = build(status: 204, body: '', parse_body: NO_BODY)

    assert_outcome response, [:succeeded]
    assert_nil response.body
  end

  def test_unparseable_2xx_body_is_uncertain
    ['not json', '', '[1,2]', 'null'].each do |raw_body|
      response = build(status: 200, body: raw_body)

      assert_outcome response, [:uncertain]
      assert_equal :parse_error, response.http_error
      assert_equal 200, response.http_status
      assert_equal raw_body, response.raw_body
      assert_nil response.body
    end
  end

  def test_4xx_fails_with_parsed_errors
    raw_body = '{"errors":[{"code":"currency:invalid_currency","message":"Currency is not valid","param":"currency","type":"invalid_request_error"}]}'
    response = build(status: 422, body: raw_body)

    assert_outcome response, [:failed]
    assert_nil response.body
    assert_equal :client_error, response.http_error
    assert_equal 1, response.api_errors.size

    error = response.api_errors.first #: as !nil

    assert_equal ['currency:invalid_currency', 'Currency is not valid', 'currency', 'invalid_request_error'], [error.code, error.message, error.param, error.type]
  end

  def test_4xx_reads_an_error_list_sent_as_a_bare_array
    response = build(status: 422, body: '[{"code":"charge:not_possible_decision","param":"charge"}]')

    assert_outcome response, [:failed]
    assert_equal([%w[charge:not_possible_decision charge]], response.api_errors.map { |error| [error.code, error.param] })
  end

  def test_4xx_reads_errors_keyed_by_field
    response = build(status: 422, body: '{"errors":{"charge":["is not completable"],"amount":["is too big","is odd"]}}')

    assert_outcome response, [:failed]
    assert_equal([['charge', 'is not completable'], ['amount', 'is too big'], ['amount', 'is odd']], response.api_errors.map { |error| [error.param, error.message] })
    assert(response.api_errors.all? { |error| error.code.nil? })
  end

  def test_4xx_reads_a_single_error_message
    response = build(status: 401, body: '{"error":"Invalid authentication credentials."}')

    assert_outcome response, [:failed]
    assert_equal([[nil, 'Invalid authentication credentials.']], response.api_errors.map { |error| [error.param, error.message] })
  end

  def test_4xx_without_error_list_fails_with_no_errors
    ["Check your 'Accept' header.", '{"url":["is invalid"]}', ''].each do |raw_body|
      response = build(status: 401, body: raw_body)

      assert_outcome response, [:failed]
      assert_equal :client_error, response.http_error
      assert_empty response.api_errors
      assert_equal raw_body, response.raw_body
    end
  end

  def test_5xx_is_uncertain_server_error
    response = build(status: 503, body: 'Service Unavailable')

    assert_outcome response, [:uncertain]
    assert_equal :server_error, response.http_error
    assert_empty response.api_errors
    assert_equal 503, response.http_status
  end

  def test_other_statuses_are_uncertain_unexpected_status
    [101, 302].each do |status|
      response = build(status:, body: '')

      assert_outcome response, [:uncertain]
      assert_equal :unexpected_status, response.http_error
    end
  end

  def test_transport_errors_are_uncertain
    %i[timeout connection_failed ssl_error].each do |error|
      response = build(error:)

      assert_outcome response, [:uncertain]
      assert_equal error, response.http_error
      assert_nil response.http_status
      assert_nil response.raw_body
    end
  end

  def test_transport_errors_skip_body_parsing
    parse_body = ->(_raw) { flunk 'must not parse' }

    assert_equal :timeout, build(error: :timeout, parse_body:).http_error
  end
end
