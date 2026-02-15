# frozen_string_literal: true

module WebRTC
  class RTCSctpTransport
    STATES = %i[connecting connected closed].freeze

    attr_reader :transport, :max_message_size, :max_channels, :state

    def initialize(options = {})
      @transport = options[:transport] || RTCDtlsTransport.new
      @state = :connecting
      @max_message_size = options[:max_message_size] || 262_144
      @max_channels = options[:max_channels] || 65_535
      @callbacks = {}
      @ptr = options[:ptr]
    end

    def on_state_change(&block)
      @callbacks[:state_change] = block
    end

    private

    def set_state(new_state)
      return if @state == new_state

      @state = new_state
      @callbacks[:state_change]&.call
    end
  end
end
