# frozen_string_literal: true

module WebRTC
  class RTCIceTransport
    STATES = %i[new checking connected completed failed disconnected closed].freeze
    GATHERING_STATES = %i[new gathering complete].freeze
    ROLES = %i[controlling controlled unknown].freeze

    attr_reader :role, :component, :state, :gathering_state

    def initialize(options = {})
      @state = :new
      @gathering_state = :new
      @role = options[:role] || :unknown
      @component = options[:component] || :rtp
      @local_candidates = []
      @remote_candidates = []
      @local_parameters = nil
      @remote_parameters = nil
      @callbacks = {}
      @ptr = options[:ptr]
    end

    def get_local_candidates
      @local_candidates.dup
    end

    def get_remote_candidates
      @remote_candidates.dup
    end

    def get_local_parameters
      @local_parameters
    end

    def get_remote_parameters
      @remote_parameters
    end

    def get_selected_candidate_pair
      return nil if @local_candidates.empty? || @remote_candidates.empty?

      RTCIceCandidatePair.new(
        local: @local_candidates.first,
        remote: @remote_candidates.first
      )
    end

    def on_state_change(&block)
      @callbacks[:state_change] = block
    end

    def on_gathering_state_change(&block)
      @callbacks[:gathering_state_change] = block
    end

    def on_selected_candidate_pair_change(&block)
      @callbacks[:selected_candidate_pair_change] = block
    end

    private

    def set_state(new_state)
      return if @state == new_state

      @state = new_state
      @callbacks[:state_change]&.call
    end
  end

  class RTCIceCandidatePair
    attr_reader :local, :remote

    def initialize(local:, remote:)
      @local = local
      @remote = remote
    end
  end

  class RTCIceParameters
    attr_reader :username_fragment, :password

    def initialize(username_fragment:, password:)
      @username_fragment = username_fragment
      @password = password
    end

    def to_h
      {
        usernameFragment: @username_fragment,
        password: @password
      }
    end
  end
end
