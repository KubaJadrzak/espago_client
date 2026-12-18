# typed: true
# frozen_string_literal: true

require 'test_helper'

class RequestBaseTest < Minitest::Test
  BASE_URL = 'https://sandbox.espago.com'

  class Charge < Shale::Mapper
    include Shale::Builder

    attribute :id, Shale::Type::String
    attribute :state, Shale::Type::String
  end

  class CreateThing < EspagoClient::Request::Base::Post
    class Body < Shale::Mapper
      include Shale::Builder

      attribute :amount, Shale::Type::String
      attribute :currency, Shale::Type::String
      attribute :description, Shale::Type::String
    end

    RequestBody = type_member { { fixed: Body } }
    ResponseType = type_member { { fixed: EspagoClient::Response[Charge] } }

    def initialize(env:, &)
      super(env:, body: Body.build(&))
    end

    def path = 'api/charges'

    def build_response(result)
      EspagoClient::Response[Charge].new(result, ->(raw_body) { Charge.from_hash(EspagoClient::Json.parse_object(raw_body)) })
    end
  end

  class GetThing < EspagoClient::Request::Base::Get
    RequestBody = type_member { { fixed: NilClass } }
    ResponseType = type_member { { fixed: EspagoClient::Response[Charge] } }

    def path = 'api/charges/pay_1'

    def build_response(result)
      EspagoClient::Response[Charge].new(result, ->(raw_body) { Charge.from_hash(EspagoClient::Json.parse_object(raw_body)) })
    end
  end

  class UpdateThing < EspagoClient::Request::Base::Put
    RequestBody = type_member { { fixed: CreateThing::Body } }
    ResponseType = type_member { { fixed: EspagoClient::Response[NilClass] } }

    def initialize(env:, &)
      super(env:, body: CreateThing::Body.build(&))
    end

    def path = 'api/things/thg_1'

    def build_response(result) = EspagoClient::Response[NilClass].new(result, ->(_raw_body) {})
  end

  class DeleteThing < EspagoClient::Request::Base::Delete
    RequestBody = type_member { { fixed: NilClass } }
    ResponseType = type_member { { fixed: EspagoClient::Response[NilClass] } }

    def initialize(env:, client_id:)
      @client_id = client_id
      super(env:)
    end

    def path = "api/clients/#{@client_id}"

    def build_response(result) = EspagoClient::Response[NilClass].new(result, ->(_raw_body) {})
  end

  def setup
    @env = EspagoClient::Env.new(base_url: BASE_URL, app_id: 'ms_app', password: 'secret')
  end

  def create_thing
    CreateThing.new(env: @env) do |b|
      b.amount = '10.00'
      b.currency = 'PLN'
    end
  end

  def test_new_builds_the_body_without_sending
    request = create_thing

    assert_same @env, request.env
    assert_equal '{"amount":"10.00","currency":"PLN"}', request.body.to_json
    assert_not_requested :any, /espago/
  end

  def test_call_sends_the_request_and_attaches_the_parsed_response
    stub_request(:post, "#{BASE_URL}/api/charges").to_return(status: 201, body: '{"id":"pay_1","state":"new"}')
    request = create_thing

    assert_same request, request.call
    assert_requested :post, "#{BASE_URL}/api/charges", body: '{"amount":"10.00","currency":"PLN"}'
    assert_predicate request, :sent?
    assert_predicate request, :response?

    response = request.response

    assert_predicate response, :request_succeeded?

    charge = response.body #: as !nil

    assert_instance_of Charge, charge
    assert_equal %w[pay_1 new], [charge.id, charge.state]
  end

  def test_second_call_raises_without_sending_again
    stub_request(:post, "#{BASE_URL}/api/charges").to_return(status: 201, body: '{"id":"pay_1"}')
    request = create_thing.call
    response = request.response

    error = assert_raises(EspagoClient::Error) { request.call }

    assert_equal 'the request was already sent', error.message
    assert_requested :post, "#{BASE_URL}/api/charges", times: 1
    assert_same response, request.response
  end

  def test_response_raises_before_call
    request = create_thing

    refute_predicate request, :sent?
    refute_predicate request, :response?

    error = assert_raises(EspagoClient::Error) { request.response }

    assert_equal 'the request has not been sent', error.message
  end

  def test_call_that_raises_spends_the_request_without_a_response
    stub_request(:post, "#{BASE_URL}/api/charges").to_raise(ArgumentError)
    request = create_thing

    assert_raises(ArgumentError) { request.call }
    assert_predicate request, :sent?
    refute_predicate request, :response?

    error = assert_raises(EspagoClient::Error) { request.response }

    assert_equal 'the request was sent but got no response', error.message
    assert_raises(EspagoClient::Error) { request.call }
    assert_requested :post, "#{BASE_URL}/api/charges", times: 1
  end

  def test_call_reports_a_failed_request_for_espago_errors
    stub_request(:post, "#{BASE_URL}/api/charges").to_return(status: 422, body: '{"errors":[{"code":"amount:invalid","param":"amount"}]}')

    response = create_thing.call.response

    assert_predicate response, :request_failed?
    assert_equal ['amount'], response.api_errors.map(&:param)
  end

  def test_call_reports_an_uncertain_request_for_transport_errors
    stub_request(:post, "#{BASE_URL}/api/charges").to_raise(Net::ReadTimeout)

    request = create_thing.call
    response = request.response

    assert_predicate request, :response?
    assert_predicate response, :request_uncertain?
    assert_equal :timeout, response.http_error
  end

  def test_get_request_sends_no_body
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1").to_return(status: 200, body: '{"id":"pay_1","state":"executed"}')

    request = GetThing.new(env: @env)
    response = request.call.response

    assert_nil request.body
    assert_requested(:get, "#{BASE_URL}/api/charges/pay_1") { |sent| sent.body.nil? || sent.body.empty? }
    assert_equal({ 'id' => 'pay_1', 'state' => 'executed' }, response.body&.to_hash)
  end

  def test_put_request_sends_its_body
    stub_request(:put, "#{BASE_URL}/api/things/thg_1").to_return(status: 200, body: '{}')

    request = UpdateThing.new(env: @env) { |b| b.description = 'Plan update' }
    response = request.call.response

    assert_requested :put, "#{BASE_URL}/api/things/thg_1", body: '{"description":"Plan update"}'
    assert_predicate response, :request_succeeded?
  end

  def test_bodyless_request_uses_path_params_and_sends_no_body
    stub_request(:delete, "#{BASE_URL}/api/clients/cli_1").to_return(status: 204, body: '')

    response = DeleteThing.new(env: @env, client_id: 'cli_1').call.response

    assert_requested(:delete, "#{BASE_URL}/api/clients/cli_1") { |request| request.body.nil? || request.body.empty? }
    assert_predicate response, :request_succeeded?
    assert_nil response.body
  end
end
