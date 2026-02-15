# frozen_string_literal: true

module WebRTC
  class RTCConfiguration
    ICE_TRANSPORT_POLICIES = %i[all relay].freeze
    BUNDLE_POLICIES = %i[balanced max_compat max_bundle].freeze
    RTCP_MUX_POLICIES = %i[require].freeze

    attr_accessor :ice_servers, :ice_transport_policy, :bundle_policy, :rtcp_mux_policy, :certificates,
                  :ice_candidate_pool_size

    def initialize(options = {})
      @ice_servers = normalize_ice_servers(options[:ice_servers] || options[:iceServers] || [])
      @ice_transport_policy = options[:ice_transport_policy] || options[:iceTransportPolicy] || :all
      @bundle_policy = options[:bundle_policy] || options[:bundlePolicy] || :balanced
      @rtcp_mux_policy = options[:rtcp_mux_policy] || options[:rtcpMuxPolicy] || :require
      @certificates = options[:certificates] || []
      @ice_candidate_pool_size = options[:ice_candidate_pool_size] || options[:iceCandidatePoolSize] || 0

      validate!
    end

    def to_h
      {
        iceServers: @ice_servers.map(&:to_h),
        iceTransportPolicy: @ice_transport_policy,
        bundlePolicy: @bundle_policy,
        rtcpMuxPolicy: @rtcp_mux_policy,
        iceCandidatePoolSize: @ice_candidate_pool_size
      }
    end

    private

    def normalize_ice_servers(servers)
      servers.map do |server|
        server.is_a?(RTCIceServer) ? server : RTCIceServer.new(server)
      end
    end

    def validate!
      unless ICE_TRANSPORT_POLICIES.include?(@ice_transport_policy)
        raise InvalidParameterError, "Invalid ice_transport_policy: #{@ice_transport_policy}"
      end

      unless BUNDLE_POLICIES.include?(@bundle_policy)
        raise InvalidParameterError, "Invalid bundle_policy: #{@bundle_policy}"
      end

      return if @ice_candidate_pool_size.between?(0, 255)

      raise InvalidParameterError, 'ice_candidate_pool_size must be 0-255'
    end
  end

  class RTCIceServer
    attr_accessor :urls, :username, :credential, :credential_type

    def initialize(options = {})
      @urls = normalize_urls(options[:urls] || options[:url])
      @username = options[:username]
      @credential = options[:credential]
      @credential_type = options[:credential_type] || options[:credentialType] || :password

      validate!
    end

    def to_h
      hash = { urls: @urls }
      hash[:username] = @username if @username
      hash[:credential] = @credential if @credential
      hash[:credentialType] = @credential_type if @credential
      hash
    end

    private

    def normalize_urls(urls)
      case urls
      when String
        [urls]
      when Array
        urls
      else
        []
      end
    end

    def validate!
      raise InvalidParameterError, 'ICE server URLs required' if @urls.empty?

      @urls.each do |url|
        unless url.start_with?('stun:', 'stuns:', 'turn:', 'turns:')
          raise InvalidParameterError, "Invalid ICE server URL: #{url}"
        end
      end
    end
  end
end
