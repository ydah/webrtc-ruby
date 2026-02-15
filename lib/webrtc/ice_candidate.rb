# frozen_string_literal: true

module WebRTC
  class RTCIceCandidate
    attr_reader :candidate, :sdp_mid, :sdp_m_line_index, :username_fragment

    def initialize(init = {})
      init = init.to_h if init.respond_to?(:to_h)
      @candidate = init[:candidate] || ''
      @sdp_mid = init[:sdp_mid] || init[:sdpMid]
      @sdp_m_line_index = init[:sdp_m_line_index] || init[:sdpMLineIndex]
      @username_fragment = init[:username_fragment] || init[:usernameFragment]
      @ptr = nil
    end

    def self.from_ptr(ptr)
      return nil if ptr.nil? || ptr.null?

      candidate_str = FFI.webrtc_ice_candidate_get_candidate(ptr)
      sdp_mid_str = FFI.webrtc_ice_candidate_get_sdp_mid(ptr)
      sdp_m_line_index = FFI.webrtc_ice_candidate_get_sdp_mline_index(ptr)

      ice = new(
        candidate: candidate_str,
        sdp_mid: sdp_mid_str,
        sdp_m_line_index: sdp_m_line_index
      )
      ice.instance_variable_set(:@ptr, ptr)
      ice
    end

    def to_ptr
      return @ptr if @ptr && !@ptr.null?

      error = FFI::Error.new
      @ptr = FFI.webrtc_ice_candidate_create(
        candidate,
        sdp_mid,
        sdp_m_line_index || 0,
        error
      )
      raise OperationError, error[:message] if error[:code] != 0

      @ptr
    end

    def to_h
      {
        candidate: candidate,
        sdpMid: sdp_mid,
        sdpMLineIndex: sdp_m_line_index,
        usernameFragment: username_fragment
      }
    end

    def release
      return unless @ptr && !@ptr.null?

      FFI.webrtc_ice_candidate_destroy(@ptr)
      @ptr = nil
    end
  end
end
