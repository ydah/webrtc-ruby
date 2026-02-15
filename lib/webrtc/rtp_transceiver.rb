# frozen_string_literal: true

module WebRTC
  class RTCRtpTransceiver
    DIRECTIONS = %i[sendrecv sendonly recvonly inactive stopped].freeze

    attr_reader :mid, :sender, :receiver, :stopped, :current_direction, :native_track_id
    attr_accessor :direction

    def initialize(options = {})
      @mid = options[:mid]
      @sender = options[:sender] || RTCRtpSender.new
      @receiver = options[:receiver] || RTCRtpReceiver.new
      @direction = options[:direction] || :sendrecv
      @current_direction = nil
      @stopped = false
      @ptr = options[:ptr]
      @native_track_id = options[:native_track_id]
    end

    def stop
      @stopped = true
      @direction = :stopped
      @sender&.replace_track(nil)
    end

    def set_codec_preferences(codecs)
      @codec_preferences = codecs
    end

    def stopped?
      @stopped
    end
  end

  RTPTransceiver = RTCRtpTransceiver
  RTPTransceiverDirection = RTCRtpTransceiver::DIRECTIONS
  RTCRtpTransceiverDirection = RTCRtpTransceiver::DIRECTIONS
end
