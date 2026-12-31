# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ClientCreateTest < Minitest::Test
  #: -> void
  def test_sends_a_card_token
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Client::Create.new(env:) do |b|
      b.description = 'customer 1'
      b.email = 'customer@example.com'
      b.card = 'cc_1'
    end

    assert_equal '{"description":"customer 1","email":"customer@example.com","card":"cc_1"}', request.body.to_json
  end

  #: -> void
  def test_sends_raw_card_data_as_an_object
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Client::Create.new(env:) do |b|
      b.card = EspagoClient::Model::CardData.new(
        first_name: 'John', last_name: 'Doe', number: '4012000000020006', verification_value: '123', year: 2031, month: 1,
      )
    end

    expected = {
      'card' => { 'first_name' => 'John', 'last_name' => 'Doe', 'number' => '4012000000020006', 'verification_value' => '123', 'year' => 2031, 'month' => 1 },
    }

    assert_equal expected, JSON.parse(request.body.to_json)
  end

  #: -> void
  def test_sends_a_network_token
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Client::Create.new(env:) do |b|
      b.network_token = EspagoClient::Model::NetworkTokenData.new(number: '4895370012003478', year: 2031, month: 1, type: 'VI')
    end

    assert_equal '{"network_token":{"number":"4895370012003478","year":2031,"month":1,"type":"VI"}}', request.body.to_json
  end

  #: -> void
  def test_posts_to_clients_and_parses_the_client
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/clients').to_return(status: 201, body: File.read('test/fixtures/client.json'))

    request = EspagoClient::Request::Client::Create.new(env:) { |b| b.card = 'cc_1' }
    response = request.call.response

    assert_requested :post, 'https://sandbox.espago.com/api/clients', body: '{"card":"cc_1"}'
    assert_instance_of EspagoClient::Request::Client::Create::Response, response

    client = response.body #: as !nil
    card = client.card #: as !nil

    assert_equal 'cli_a34b-PyzXW01cV-D', client.id
    assert_equal 'probe@example.com', client.email
    assert_equal Time.at(1_797_545_312), client.created_at
    refute client.deleted
    assert_equal 'VI', card.company
    assert_equal '0006', card.last4
    assert_nil card.authorized
  end

  #: -> void
  def test_returns_espagos_errors_when_it_rejects_the_client
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    raw_body = '{"errors":[{"code":"card:invalid","message":"Card is invalid","param":"card","type":"invalid_request_error"}]}'
    stub_request(:post, 'https://sandbox.espago.com/api/clients').to_return(status: 422, body: raw_body)

    request = EspagoClient::Request::Client::Create.new(env:) { |b| b.card = 'cc_1' }
    response = request.call.response

    assert_predicate response, :request_failed?
    assert_equal ['card:invalid'], response.api_errors.map(&:code)
  end
end
