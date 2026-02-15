# frozen_string_literal: true

module WebRTC
  class RTCDtlsTransport
    STATES = %i[new connecting connected closed failed].freeze

    attr_reader :ice_transport, :state

    def initialize(options = {})
      @ice_transport = options[:ice_transport] || RTCIceTransport.new
      @state = :new
      @remote_certificates = []
      @callbacks = {}
      @ptr = options[:ptr]
    end

    def get_remote_certificates
      @remote_certificates.dup
    end

    def on_state_change(&block)
      @callbacks[:state_change] = block
    end

    def on_error(&block)
      @callbacks[:error] = block
    end

    private

    def set_state(new_state)
      return if @state == new_state

      @state = new_state
      @callbacks[:state_change]&.call
    end
  end

  class RTCDtlsFingerprint
    attr_reader :algorithm, :value

    def initialize(algorithm:, value:)
      @algorithm = algorithm
      @value = value
    end

    def to_h
      {
        algorithm: @algorithm,
        value: @value
      }
    end
  end
end
