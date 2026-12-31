# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeListTest < Minitest::Test
  #: -> void
  def test_sends_the_page_per_and_client_as_query
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges')
      .with(query: { page: '2', per: '5', client: 'cli_a34A64VlDpikSNBJ' })
      .to_return(status: 200, body: File.read('test/fixtures/charge_list.json'))

    request = EspagoClient::Request::Charge::List.new(env:, page: 2, per: 5, client: 'cli_a34A64VlDpikSNBJ')
    request.call

    assert_nil request.body
    assert_equal({ page: 2, per: 5, client: 'cli_a34A64VlDpikSNBJ' }, request.query)
    assert_requested :get, 'https://sandbox.espago.com/api/charges', query: { page: '2', per: '5', client: 'cli_a34A64VlDpikSNBJ' }
  end

  #: -> void
  def test_without_arguments_sends_no_query
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges').to_return(status: 200, body: File.read('test/fixtures/charge_list.json'))

    request = EspagoClient::Request::Charge::List.new(env:)
    request.call

    assert_empty request.query
    assert_requested :get, 'https://sandbox.espago.com/api/charges'
  end

  #: -> void
  def test_parses_the_count_and_the_charges
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges')
      .with(query: { per: '2' })
      .to_return(status: 200, body: File.read('test/fixtures/charge_list.json'))

    response = EspagoClient::Request::Charge::List.new(env:, per: 2).call.response

    assert_instance_of EspagoClient::Request::Charge::List::Response, response

    list = response.body #: as !nil
    charges = list.charges #: as !nil

    assert_equal 8315, list.count
    assert_equal %w[discarded executed], charges.map(&:state)
  end
end
