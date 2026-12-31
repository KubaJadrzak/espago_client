# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ResponseTest < Minitest::Test
  #: -> void
  def test_2xx_succeeds_with_parsed_body
    result = EspagoClient::Connection::Result.new(status: 201, body: '{"id":"pay_1"}', error: nil)
    response = EspagoClient::Response::Charge.new(result)

    assert_predicate response, :request_succeeded?
    refute_predicate response, :request_failed?
    refute_predicate response, :request_uncertain?
    assert_equal 'pay_1', response.body&.id
    assert_empty response.api_errors
    assert_nil response.http_error
    assert_equal 201, response.http_status
    assert_equal '{"id":"pay_1"}', response.raw_body
  end

  #: -> void
  def test_204_without_expected_body_succeeds
    result = EspagoClient::Connection::Result.new(status: 204, body: '', error: nil)
    response = EspagoClient::Request::Client::Delete::Response.new(result)

    assert_predicate response, :request_succeeded?
    refute_predicate response, :request_failed?
    refute_predicate response, :request_uncertain?
    assert_nil response.body
  end

  #: -> void
  def test_unparseable_2xx_body_is_uncertain
    ['not json', '', '[1,2]', 'null'].each do |raw_body|
      result = EspagoClient::Connection::Result.new(status: 200, body: raw_body, error: nil)
      response = EspagoClient::Response::Charge.new(result)

      refute_predicate response, :request_succeeded?
      refute_predicate response, :request_failed?
      assert_predicate response, :request_uncertain?
      assert_equal :parse_error, response.http_error
      assert_equal 200, response.http_status
      assert_equal raw_body, response.raw_body
      assert_nil response.body
    end
  end

  #: -> void
  def test_4xx_fails_with_parsed_errors
    raw_body = '{"errors":[{"code":"currency:invalid_currency","message":"Currency is not valid","param":"currency","type":"invalid_request_error"}]}'
    result = EspagoClient::Connection::Result.new(status: 422, body: raw_body, error: nil)
    response = EspagoClient::Response::Charge.new(result)

    refute_predicate response, :request_succeeded?
    assert_predicate response, :request_failed?
    refute_predicate response, :request_uncertain?
    assert_nil response.body
    assert_equal :client_error, response.http_error
    assert_equal 1, response.api_errors.size

    error = response.api_errors.first #: as !nil

    assert_equal 'currency:invalid_currency', error.code
    assert_equal 'Currency is not valid', error.message
    assert_equal 'currency', error.param
    assert_equal 'invalid_request_error', error.type
  end

  #: -> void
  def test_4xx_reads_an_error_list_sent_as_a_bare_array
    raw_body = '[{"code":"charge:not_possible_decision","param":"charge"}]'
    result = EspagoClient::Connection::Result.new(status: 422, body: raw_body, error: nil)
    response = EspagoClient::Response::Charge.new(result)

    assert_predicate response, :request_failed?
    assert_equal([%w[charge:not_possible_decision charge]], response.api_errors.map { |error| [error.code, error.param] })
  end

  #: -> void
  def test_4xx_reads_errors_keyed_by_field
    raw_body = '{"errors":{"charge":["is not completable"],"amount":["is too big","is odd"]}}'
    result = EspagoClient::Connection::Result.new(status: 422, body: raw_body, error: nil)
    response = EspagoClient::Response::Charge.new(result)

    assert_predicate response, :request_failed?
    assert_equal(
      [[nil, 'charge', 'is not completable'], [nil, 'amount', 'is too big'], [nil, 'amount', 'is odd']],
      response.api_errors.map { |error| [error.code, error.param, error.message] },
    )
  end

  #: -> void
  def test_4xx_reads_a_single_error_message
    raw_body = '{"error":"Invalid authentication credentials."}'
    result = EspagoClient::Connection::Result.new(status: 401, body: raw_body, error: nil)
    response = EspagoClient::Response::Charge.new(result)

    assert_predicate response, :request_failed?
    assert_equal([[nil, 'Invalid authentication credentials.']], response.api_errors.map { |error| [error.param, error.message] })
  end

  #: -> void
  def test_4xx_without_error_list_fails_with_no_errors
    ["Check your 'Accept' header.", '{"url":["is invalid"]}', '"Unauthorized"', ''].each do |raw_body|
      result = EspagoClient::Connection::Result.new(status: 401, body: raw_body, error: nil)
      response = EspagoClient::Response::Charge.new(result)

      refute_predicate response, :request_succeeded?
      assert_predicate response, :request_failed?
      refute_predicate response, :request_uncertain?
      assert_equal :client_error, response.http_error
      assert_empty response.api_errors
      assert_equal raw_body, response.raw_body
    end
  end

  #: -> void
  def test_5xx_is_uncertain_server_error
    result = EspagoClient::Connection::Result.new(status: 503, body: 'Service Unavailable', error: nil)
    response = EspagoClient::Response::Charge.new(result)

    refute_predicate response, :request_succeeded?
    refute_predicate response, :request_failed?
    assert_predicate response, :request_uncertain?
    assert_equal :server_error, response.http_error
    assert_empty response.api_errors
    assert_equal 503, response.http_status
  end

  #: -> void
  def test_other_statuses_are_uncertain_unexpected_status
    [101, 302].each do |status|
      result = EspagoClient::Connection::Result.new(status:, body: '', error: nil)
      response = EspagoClient::Response::Charge.new(result)

      refute_predicate response, :request_succeeded?
      refute_predicate response, :request_failed?
      assert_predicate response, :request_uncertain?
      assert_equal :unexpected_status, response.http_error
    end
  end

  #: -> void
  def test_transport_errors_are_uncertain
    %i[timeout connection_failed ssl_error].each do |error|
      result = EspagoClient::Connection::Result.new(status: nil, body: nil, error:)
      response = EspagoClient::Response::Charge.new(result)

      refute_predicate response, :request_succeeded?
      refute_predicate response, :request_failed?
      assert_predicate response, :request_uncertain?
      assert_equal error, response.http_error
      assert_nil response.http_status
      assert_nil response.raw_body
      assert_nil response.body
    end
  end
end
