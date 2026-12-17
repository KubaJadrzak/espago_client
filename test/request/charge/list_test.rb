# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeListTest < Minitest::Test
  include TestSupport

  def test_sends_the_page_per_and_client_as_query
    stub_request(:get, "#{BASE_URL}/api/charges").with(query: { page: '2', per: '5', client: 'cli_a34A64VlDpikSNBJ' }).to_return(status: 200, body: fixture('charge_list'))

    request = EspagoClient::Request::Charge::List.new(env: build_env, page: 2, per: 5, client: 'cli_a34A64VlDpikSNBJ')
    request.call

    assert_nil request.body
    assert_equal({ page: 2, per: 5, client: 'cli_a34A64VlDpikSNBJ' }, request.query)
  end

  def test_without_arguments_sends_no_query
    stub_request(:get, "#{BASE_URL}/api/charges").to_return(status: 200, body: fixture('charge_list'))

    request = EspagoClient::Request::Charge::List.new(env: build_env)
    request.call

    assert_empty request.query
    assert_requested :get, "#{BASE_URL}/api/charges"
  end

  def test_parses_the_count_and_the_charges
    stub_request(:get, "#{BASE_URL}/api/charges").with(query: { per: '2' }).to_return(status: 200, body: fixture('charge_list'))

    list = EspagoClient::Request::Charge::List.new(env: build_env, per: 2).call.response.body #: as !nil
    charges = list.charges || []

    assert_equal 8315, list.count
    assert_equal %w[discarded executed], charges.map(&:state)
  end
end
