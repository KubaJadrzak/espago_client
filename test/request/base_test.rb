# typed: strict
# frozen_string_literal: true

require 'test_helper'

class RequestBaseTest < Minitest::Test
  class Thing < Shale::Mapper
    include Shale::Builder

    attribute :id, Shale::Type::String
    attribute :name, Shale::Type::String
  end

  class ThingResponse < EspagoClient::Response
    Body = type_member { { fixed: Thing } }

    private

    # @override
    #: (String raw_body) -> Thing
    def parse_body(raw_body) = Thing.from_hash(EspagoClient::Json.parse_object(raw_body))
  end

  class UpdateThing < EspagoClient::Request::Base::Put
    RequestBody = type_member { { fixed: Thing } }
    ResponseType = type_member { { fixed: ThingResponse } }

    # @override
    #: -> String
    def path = 'api/things/thg_1'

    # @override
    #: (EspagoClient::Connection::Result result) -> ThingResponse
    def build_response(result) = ThingResponse.new(result)
  end

  #: -> void
  def test_new_builds_the_body_without_sending
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Charge::Create.new(env:) do |b|
      b.amount = BigDecimal('10')
      b.currency = 'PLN'
    end

    assert_same env, request.env
    assert_equal '{"amount":"10.00","currency":"PLN"}', request.body.to_json
    assert_not_requested :any, /espago/
  end

  #: -> void
  def test_call_sends_the_request_and_attaches_the_parsed_response
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges').to_return(status: 201, body: '{"id":"pay_1","state":"new"}')

    request = EspagoClient::Request::Charge::Create.new(env:) { |b| b.amount = BigDecimal('10') }

    assert_same request, request.call
    assert_requested :post, 'https://sandbox.espago.com/api/charges', body: '{"amount":"10.00"}'
    assert_predicate request, :sent?
    assert_predicate request, :response?
    assert_predicate request.response, :request_succeeded?
    assert_equal 'pay_1', request.response.body&.id
    assert_equal 'new', request.response.body&.state
  end

  #: -> void
  def test_second_call_raises_without_sending_again
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges').to_return(status: 201, body: '{"id":"pay_1"}')

    request = EspagoClient::Request::Charge::Create.new(env:) { |b| b.amount = BigDecimal('10') }
    response = request.call.response
    error = assert_raises(EspagoClient::Error) { request.call }

    assert_equal 'the request was already sent', error.message
    assert_requested :post, 'https://sandbox.espago.com/api/charges', times: 1
    assert_same response, request.response
  end

  #: -> void
  def test_response_raises_before_call
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Charge::Create.new(env:) { |b| b.amount = BigDecimal('10') }

    refute_predicate request, :sent?
    refute_predicate request, :response?

    error = assert_raises(EspagoClient::Error) { request.response }

    assert_equal 'the request has not been sent', error.message
  end

  #: -> void
  def test_call_that_raises_spends_the_request_without_a_response
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges').to_raise(ArgumentError)

    request = EspagoClient::Request::Charge::Create.new(env:) { |b| b.amount = BigDecimal('10') }

    assert_raises(ArgumentError) { request.call }
    assert_predicate request, :sent?
    refute_predicate request, :response?

    error = assert_raises(EspagoClient::Error) { request.response }

    assert_equal 'the request was sent but got no response', error.message
    assert_raises(EspagoClient::Error) { request.call }
    assert_requested :post, 'https://sandbox.espago.com/api/charges', times: 1
  end

  #: -> void
  def test_call_reports_a_failed_request_for_espago_errors
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    raw_body = '{"errors":[{"code":"amount:invalid","param":"amount"}]}'
    stub_request(:post, 'https://sandbox.espago.com/api/charges').to_return(status: 422, body: raw_body)

    request = EspagoClient::Request::Charge::Create.new(env:) { |b| b.amount = BigDecimal('10') }
    response = request.call.response

    assert_predicate response, :request_failed?
    assert_equal ['amount'], response.api_errors.map(&:param)
  end

  #: -> void
  def test_call_reports_an_uncertain_request_for_transport_errors
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges').to_raise(Net::ReadTimeout)

    request = EspagoClient::Request::Charge::Create.new(env:) { |b| b.amount = BigDecimal('10') }
    response = request.call.response

    assert_predicate request, :response?
    assert_predicate response, :request_uncertain?
    assert_equal :timeout, response.http_error
  end

  #: -> void
  def test_get_request_sends_no_body
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1').to_return(status: 200, body: '{"id":"pay_1"}')

    request = EspagoClient::Request::Charge::Get.new(env:, charge_id: 'pay_1')
    request.call

    assert_nil request.body
    assert_requested(:get, 'https://sandbox.espago.com/api/charges/pay_1') { |sent| sent.body.nil? || sent.body.empty? }
  end

  #: -> void
  def test_delete_request_sends_no_body
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:delete, 'https://sandbox.espago.com/api/clients/cli_1').to_return(status: 204, body: '')

    request = EspagoClient::Request::Client::Delete.new(env:, client_id: 'cli_1')
    request.call

    assert_nil request.body
    assert_requested(:delete, 'https://sandbox.espago.com/api/clients/cli_1') { |sent| sent.body.nil? || sent.body.empty? }
  end

  #: -> void
  def test_a_custom_put_request_sends_its_body_and_attaches_its_own_response
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:put, 'https://sandbox.espago.com/api/things/thg_1').to_return(status: 200, body: '{"id":"thg_1","name":"plan"}')

    request = UpdateThing.new(env:, body: Thing.new(name: 'plan'))
    response = request.call.response

    assert_requested :put, 'https://sandbox.espago.com/api/things/thg_1', body: '{"name":"plan"}'
    assert_instance_of ThingResponse, response
    assert_predicate response, :request_succeeded?
    assert_equal({ 'id' => 'thg_1', 'name' => 'plan' }, response.body&.to_hash)
  end
end
