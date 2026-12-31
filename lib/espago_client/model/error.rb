# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class Error < Base
      attribute :code, Shale::Type::String
      attribute :message, Shale::Type::String
      attribute :param, Shale::Type::String
      attribute :type, Shale::Type::String
    end
  end
end
