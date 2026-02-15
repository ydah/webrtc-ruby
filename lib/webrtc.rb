# frozen_string_literal: true

require 'securerandom'

require_relative 'webrtc/version'
require_relative 'webrtc/errors'
require_relative 'webrtc/ffi/library'
require_relative 'webrtc/promise'
require_relative 'webrtc/parity_types'
require_relative 'webrtc/observers'
require_relative 'webrtc/session_description'
require_relative 'webrtc/ice_candidate'
require_relative 'webrtc/media_stream_track'
require_relative 'webrtc/media_stream'
require_relative 'webrtc/media_interfaces'
require_relative 'webrtc/video_frame'
require_relative 'webrtc/rtp_sender'
require_relative 'webrtc/rtp_receiver'
require_relative 'webrtc/rtp_transceiver'
require_relative 'webrtc/ice_transport'
require_relative 'webrtc/dtls_transport'
require_relative 'webrtc/sctp_transport'
require_relative 'webrtc/stats_report'
require_relative 'webrtc/dtmf_sender'
require_relative 'webrtc/configuration'
require_relative 'webrtc/data_channel'
require_relative 'webrtc/peer_connection'
require_relative 'webrtc/factory'

module WebRTC
  class << self
    def init
      result = FFI.webrtc_init
      raise InitializationError, 'Failed to initialize WebRTC' unless result.zero?

      true
    end

    def cleanup
      FFI.webrtc_cleanup
    end
  end
end
