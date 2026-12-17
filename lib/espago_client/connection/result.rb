# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Connection
    class Result
      #: Integer?
      attr_reader :status

      #: String?
      attr_reader :body

      #: Symbol?
      attr_reader :error

      #: (status: Integer?, body: String?, error: Symbol?) -> void
      def initialize(status:, body:, error:)
        @status = status
        @body = body
        @error = error
      end
    end
  end
end
