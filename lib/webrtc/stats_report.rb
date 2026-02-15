# frozen_string_literal: true

module WebRTC
  class RTCStatsReport
    include Enumerable

    def initialize(stats = {})
      @stats = stats
    end

    def [](id)
      @stats[id]
    end

    def each(&block)
      @stats.each(&block)
    end

    def size
      @stats.size
    end

    def keys
      @stats.keys
    end

    def values
      @stats.values
    end

    def get(id)
      @stats[id]
    end

    def has?(id)
      @stats.key?(id)
    end

    def to_h
      @stats.dup
    end
  end

  class RTCStats
    TYPES = %i[
      codec inbound_rtp outbound_rtp remote_inbound_rtp remote_outbound_rtp
      media_source csrc peer_connection data_channel transceiver sender
      receiver transport candidate_pair local_candidate remote_candidate
      certificate ice_server
    ].freeze

    attr_reader :id, :timestamp, :type

    def initialize(options = {})
      @id = options[:id] || generate_id
      @timestamp = options[:timestamp] || Time.now.to_f * 1000
      @type = options[:type]
    end

    def to_h
      {
        id: @id,
        timestamp: @timestamp,
        type: @type
      }
    end

    private

    def generate_id
      "stats-#{SecureRandom.uuid}"
    end
  end

  class RTCInboundRtpStreamStats < RTCStats
    attr_reader :ssrc, :kind, :packets_received, :bytes_received, :packets_lost, :jitter, :frames_decoded,
                :frames_dropped

    def initialize(options = {})
      super(options.merge(type: :inbound_rtp))
      @ssrc = options[:ssrc]
      @kind = options[:kind]
      @packets_received = options[:packets_received] || 0
      @bytes_received = options[:bytes_received] || 0
      @packets_lost = options[:packets_lost] || 0
      @jitter = options[:jitter] || 0.0
      @frames_decoded = options[:frames_decoded] || 0
      @frames_dropped = options[:frames_dropped] || 0
    end

    def to_h
      super.merge(
        ssrc: @ssrc,
        kind: @kind,
        packetsReceived: @packets_received,
        bytesReceived: @bytes_received,
        packetsLost: @packets_lost,
        jitter: @jitter,
        framesDecoded: @frames_decoded,
        framesDropped: @frames_dropped
      )
    end
  end

  class RTCOutboundRtpStreamStats < RTCStats
    attr_reader :ssrc, :kind, :packets_sent, :bytes_sent, :frames_encoded, :target_bitrate, :frames_per_second

    def initialize(options = {})
      super(options.merge(type: :outbound_rtp))
      @ssrc = options[:ssrc]
      @kind = options[:kind]
      @packets_sent = options[:packets_sent] || 0
      @bytes_sent = options[:bytes_sent] || 0
      @frames_encoded = options[:frames_encoded] || 0
      @target_bitrate = options[:target_bitrate]
      @frames_per_second = options[:frames_per_second]
    end

    def to_h
      super.merge(
        ssrc: @ssrc,
        kind: @kind,
        packetsSent: @packets_sent,
        bytesSent: @bytes_sent,
        framesEncoded: @frames_encoded,
        targetBitrate: @target_bitrate,
        framesPerSecond: @frames_per_second
      )
    end
  end

  class RTCTransportStats < RTCStats
    attr_reader :bytes_sent, :bytes_received, :dtls_state, :selected_candidate_pair_id

    def initialize(options = {})
      super(options.merge(type: :transport))
      @bytes_sent = options[:bytes_sent] || 0
      @bytes_received = options[:bytes_received] || 0
      @dtls_state = options[:dtls_state] || :new
      @selected_candidate_pair_id = options[:selected_candidate_pair_id]
    end

    def to_h
      super.merge(
        bytesSent: @bytes_sent,
        bytesReceived: @bytes_received,
        dtlsState: @dtls_state,
        selectedCandidatePairId: @selected_candidate_pair_id
      )
    end
  end

  class RTCPeerConnectionStats < RTCStats
    attr_reader :data_channels_opened, :data_channels_closed

    def initialize(options = {})
      super(options.merge(type: :peer_connection))
      @data_channels_opened = options[:data_channels_opened] || 0
      @data_channels_closed = options[:data_channels_closed] || 0
    end

    def to_h
      super.merge(
        dataChannelsOpened: @data_channels_opened,
        dataChannelsClosed: @data_channels_closed
      )
    end
  end

  class RTCDataChannelStats < RTCStats
    attr_reader :label, :protocol, :data_channel_identifier, :state, :messages_sent, :bytes_sent, :messages_received,
                :bytes_received

    def initialize(options = {})
      super(options.merge(type: :data_channel))
      @label = options[:label]
      @protocol = options[:protocol]
      @data_channel_identifier = options[:data_channel_identifier]
      @state = options[:state] || :connecting
      @messages_sent = options[:messages_sent] || 0
      @bytes_sent = options[:bytes_sent] || 0
      @messages_received = options[:messages_received] || 0
      @bytes_received = options[:bytes_received] || 0
    end

    def to_h
      super.merge(
        label: @label,
        protocol: @protocol,
        dataChannelIdentifier: @data_channel_identifier,
        state: @state,
        messagesSent: @messages_sent,
        bytesSent: @bytes_sent,
        messagesReceived: @messages_received,
        bytesReceived: @bytes_received
      )
    end
  end
end
