# typed: true
# frozen_string_literal: true

require 'test_helper'

class RequestResponseTypeTest < Minitest::Test
  include TestSupport

  Request = EspagoClient::Request
  Response = EspagoClient::Response

  def requests
    env = build_env
    charge = { env:, charge_id: 'pay_1' }
    client = { env:, client_id: 'cli_1' }
    fill = ->(_body) {}
    {
      Request::Charge::Create.new(env:, &fill)                                => Response::Charge,
      Request::Charge::Init.new(env:, &fill)                                  => Response::Charge,
      Request::Charge::RegisterSecureWebPage.new(env:, &fill)                 => Response::Charge,
      Request::Charge::Get.new(**charge)                                      => Response::Charge,
      Request::Charge::GetByExternalId.new(env:, external_id: 'order_1')      => Response::Charge,
      Request::Charge::Complete.new(**charge)                                 => Response::Charge,
      Request::Charge::Discard.new(**charge)                                  => Response::Charge,
      Request::Charge::DecideDcc.new(**charge, &fill)                         => Response::Charge,
      Request::Charge::Reverse.new(**charge)                                  => Response::Charge,
      Request::Charge::Refund.new(**charge)                                   => Response::ChargeRefund,
      Request::Charge::List.new(env:)                                         => Request::Charge::List::Response,
      Request::Refund::CreateWithoutCharge.new(env:, &fill)                   => Response::ChargeRefund,
      Request::Refund::Get.new(**charge, refund_id: 'rfd_1')                  => Response::Refund,
      Request::Refund::GetByExternalId.new(**charge, external_id: 'refund_1') => Response::Refund,
      Request::Refund::List.new(**charge)                                     => Request::Refund::List::Response,
      Request::Client::Create.new(env:, &fill)                                => Request::Client::Create::Response,
      Request::Client::Update.new(**client, &fill)                            => Request::Client::Update::Response,
      Request::Client::Get.new(**client)                                      => Response::Client,
      Request::Client::Authorize.new(**client)                                => Response::Client,
      Request::Client::CheckCard.new(**client)                                => Request::Client::CheckCard::Response,
      Request::Client::CreateCardPage.new(env:, &fill)                        => Request::Client::CreateCardPage::Response,
      Request::Client::Delete.new(**client)                                   => Request::Client::Delete::Response,
      Request::Client::List.new(env:)                                         => Request::Client::List::Response,
      Request::Token::CheckCard.new(env:, token_id: 'cc_1')                   => Request::Token::CheckCard::Response,
      Request::DccRates::Get.new(env:)                                        => Request::DccRates::Get::Response,
      Request::TestConnection.new(env:)                                       => Request::TestConnection::Response,
    }
  end

  def test_every_request_attaches_its_own_response_class
    stub_request(:any, /espago/).to_return(status: 200, body: '{}')

    requests.each do |request, response_class|
      response = request.call.response

      assert_instance_of response_class, response, request.class.name
      assert_predicate response, :request_succeeded?
    end
  end
end
