# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class ClientDetails < Base
      attribute :description, Shale::Type::String
      attribute :email, Shale::Type::String
    end
  end
end
