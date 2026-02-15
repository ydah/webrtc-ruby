# frozen_string_literal: true

module WebRTC
  class RTCRtpSender
    attr_reader :track, :transport, :dtmf, :native_track_id

    def initialize(options = {})
      @track = options[:track]
      @transport = options[:transport]
      @ptr = options[:ptr]
      @native_track_id = options[:native_track_id]
      @parameters = default_parameters
      @dtmf = create_dtmf_sender
    end

    private def create_dtmf_sender
      return nil unless @track&.kind == :audio

      RTCDTMFSender.new(sender: self)
    end

    public

    def self.get_capabilities(kind)
      typed = get_typed_capabilities(kind)
      {
        codecs: typed.codecs.map do |codec|
          { mime_type: codec.mime_type, clock_rate: codec.clock_rate, channels: codec.channels }
        end,
        header_extensions: typed.header_extensions.map(&:uri)
      }
    end

    def self.get_typed_capabilities(kind)
      RTCRtpCapabilities.new(
        codecs: default_codecs(kind).map do |codec|
          RTCRtpCodecCapability.new(
            mime_type: codec[:mime_type],
            clock_rate: codec[:clock_rate],
            channels: codec[:channels]
          )
        end,
        header_extensions: []
      )
    end

    def get_parameters
      @parameters.dup
    end

    def get_typed_parameters
      RTCRtpSendParameters.new(
        transaction_id: @parameters[:transaction_id],
        encodings: @parameters[:encodings],
        header_extensions: @parameters[:header_extensions],
        rtcp: RTCRtcpParameters.new(
          cname: @parameters.dig(:rtcp, :cname).to_s,
          reduced_size: !!@parameters.dig(:rtcp, :reduced_size)
        ),
        codecs: @parameters[:codecs]
      )
    end

    def set_parameters(parameters)
      @parameters = parameters.respond_to?(:to_h) ? parameters.to_h : parameters
      Promise.resolve(nil)
    end

    def replace_track(new_track)
      Promise.new do
        @track = new_track
        nil
      end
    end

    def set_streams(*streams)
      @streams = streams
    end

    def get_stats
      Promise.resolve({})
    end

    private

    def default_parameters
      {
        transaction_id: '',
        encodings: [],
        header_extensions: [],
        rtcp: { cname: '', reduced_size: false },
        codecs: []
      }
    end

    def self.default_codecs(kind)
      case kind.to_sym
      when :audio
        [
          { mime_type: 'audio/opus', clock_rate: 48_000, channels: 2 },
          { mime_type: 'audio/PCMU', clock_rate: 8000, channels: 1 },
          { mime_type: 'audio/PCMA', clock_rate: 8000, channels: 1 }
        ]
      when :video
        [
          { mime_type: 'video/VP8', clock_rate: 90_000 },
          { mime_type: 'video/VP9', clock_rate: 90_000 },
          { mime_type: 'video/H264', clock_rate: 90_000 }
        ]
      else
        []
      end
    end

    public
  end
end
