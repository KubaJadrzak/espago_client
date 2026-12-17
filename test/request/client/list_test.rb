# typed: true
# frozen_string_literal: true

require 'test_helper'

class ClientListTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/clients".freeze

  def test_sends_the_page_and_per_as_query_and_parses_the_clients
    stub_request(:get, URL).with(query: { page: '1', per: '2' }).to_return(status: 200, body: fixture('client_list'))

    request = EspagoClient::Request::Client::List.new(env: build_env, page: 1, per: 2)
    list = request.call.response.body #: as !nil

    assert_nil request.body
    assert_equal 2533, list.count
    assert_equal %w[cli_a34p8KatQxHIWAnQ cli_a34DELs2HFHwykAm], (list.clients || []).map(&:id)
  end

  def test_without_arguments_sends_no_query
    stub_request(:get, URL).to_return(status: 200, body: fixture('client_list'))

    request = EspagoClient::Request::Client::List.new(env: build_env)
    request.call

    assert_empty request.query
    assert_requested :get, URL
  end
end
