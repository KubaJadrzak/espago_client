# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ClientListTest < Minitest::Test
  #: -> void
  def test_sends_the_page_and_per_as_query_and_parses_the_clients
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/clients')
      .with(query: { page: '1', per: '2' })
      .to_return(status: 200, body: File.read('test/fixtures/client_list.json'))

    request = EspagoClient::Request::Client::List.new(env:, page: 1, per: 2)
    response = request.call.response

    assert_nil request.body
    assert_instance_of EspagoClient::Request::Client::List::Response, response

    list = response.body #: as !nil
    clients = list.clients #: as !nil

    assert_equal 2533, list.count
    assert_equal %w[cli_a34p8KatQxHIWAnQ cli_a34DELs2HFHwykAm], clients.map(&:id)
  end

  #: -> void
  def test_without_arguments_sends_no_query
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/clients').to_return(status: 200, body: File.read('test/fixtures/client_list.json'))

    request = EspagoClient::Request::Client::List.new(env:)
    request.call

    assert_empty request.query
    assert_requested :get, 'https://sandbox.espago.com/api/clients'
  end
end
