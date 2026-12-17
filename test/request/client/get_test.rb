# typed: true
# frozen_string_literal: true

require 'test_helper'

class ClientGetTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/clients/cli_9d05-phkJnJOajc0".freeze

  def test_gets_the_client_with_its_sca_payment
    stub_request(:get, URL).to_return(status: 200, body: fixture('client_with_sca_payment'))

    request = EspagoClient::Request::Client::Get.new(env: build_env, client_id: 'cli_9d05-phkJnJOajc0')
    client = request.call.response.body #: as !nil
    payment = (client.sca_payment || []).first #: as !nil

    assert_nil request.body
    assert_requested :get, URL
    assert_nil client.email
    assert_equal 'pay_9d0qcbd9wGrf4WtM', payment.payment_id
    assert_equal BigDecimal('39.99'), payment.amount
    assert_equal 'cli_9d05-phkJnJOajc0', payment.client_id
    assert_equal Time.at(1_765_831_446), payment.updated_at
  end

  def test_refuses_an_empty_client_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::Get.new(env: build_env, client_id: '') }
  end
end
