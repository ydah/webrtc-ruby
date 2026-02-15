# frozen_string_literal: true

module WebRTC
  class Error < StandardError; end

  class InitializationError < Error; end
  class OperationError < Error; end
  class InvalidStateError < Error; end
  class InvalidParameterError < Error; end
end
