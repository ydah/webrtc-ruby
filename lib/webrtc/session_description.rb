# frozen_string_literal: true

module WebRTC
  class RTCSessionDescription
    TYPES = %i[offer answer pranswer rollback].freeze

    attr_reader :type, :sdp

    def initialize(init = {})
      init = init.to_h if init.respond_to?(:to_h)
      @type = normalize_type(init[:type])
      @sdp = init[:sdp] || ''
      @ptr = nil

      validate!
    end

    def self.from_ptr(ptr)
      return nil if ptr.nil? || ptr.null?

      type_str = FFI.webrtc_session_description_get_type(ptr)
      sdp_str = FFI.webrtc_session_description_get_sdp(ptr)

      desc = new(type: type_str&.to_sym, sdp: sdp_str)
      desc.instance_variable_set(:@ptr, ptr)
      desc
    end

    def to_ptr
      return @ptr if @ptr && !@ptr.null?

      error = FFI::Error.new
      @ptr = FFI.webrtc_session_description_create(type.to_s, sdp, error)
      raise OperationError, error[:message] if error[:code] != 0

      @ptr
    end

    def to_h
      { type: type, sdp: sdp }
    end

    def release
      return unless @ptr && !@ptr.null?

      FFI.webrtc_session_description_destroy(@ptr)
      @ptr = nil
    end

    private

    def normalize_type(type)
      return nil if type.nil?

      type.to_sym
    end

    def validate!
      return if type.nil?
      return if TYPES.include?(type)

      raise InvalidParameterError, "Invalid session description type: #{type}"
    end
  end
end
