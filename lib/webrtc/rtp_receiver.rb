# frozen_string_literal: true

module WebRTC
  class RTCRtpReceiver
    attr_reader :track, :transport, :native_track_id

    def initialize(options = {})
      @track = options[:track]
      @transport = options[:transport]
      @ptr = options[:ptr]
      @native_track_id = options[:native_track_id]
      @parameters = default_parameters
    end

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

    def self.default_codecs(kind)
      RTCRtpSender.default_codecs(kind)
    end

    def get_parameters
      @parameters.dup
    end

    def get_typed_parameters
      RTCRtpReceiveParameters.new(
        header_extensions: @parameters[:header_extensions],
        rtcp: RTCRtcpParameters.new(
          cname: @parameters.dig(:rtcp, :cname).to_s,
          reduced_size: !!@parameters.dig(:rtcp, :reduced_size)
        ),
        codecs: @parameters[:codecs]
      )
    end

    def get_contributing_sources
      []
    end

    def get_synchronization_sources
      []
    end

    def get_stats
      Promise.resolve({})
    end

    private

    def default_parameters
      {
        header_extensions: [],
        rtcp: { cname: '', reduced_size: false },
        codecs: []
      }
    end
  end
end
