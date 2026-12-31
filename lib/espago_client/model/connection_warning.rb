# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class ConnectionWarning < Base
      attribute :title, Shale::Type::String
      attribute :message, Shale::Type::String
    end
  end
end
