# frozen_string_literal: true

require 'ffi'

module WebRTC
  module FFI
    extend ::FFI::Library

    LIB_NAME = case RbConfig::CONFIG['host_os']
               when /darwin/ then 'libwebrtc_ruby.dylib'
               when /mswin|mingw/ then 'webrtc_ruby.dll'
               else 'libwebrtc_ruby.so'
               end

    LIB_PATH = File.join(__dir__, '..', '..', '..', 'ext', 'webrtc_ruby', 'build', LIB_NAME)

    ffi_lib LIB_PATH if File.exist?(LIB_PATH)

    class Error < ::FFI::Struct
      layout :code, :int,
             :message, :string
    end

    class Configuration < ::FFI::Struct
      layout :ice_servers, :pointer,
             :ice_servers_count, :size_t,
             :ice_transport_policy, :pointer,
             :bundle_policy, :pointer,
             :rtcp_mux_policy, :pointer,
             :enable_ice_tcp, :bool,
             :enable_ice_udp_mux, :bool,
             :disable_auto_negotiation, :bool,
             :force_media_transport, :bool,
             :mtu, :int,
             :max_message_size, :int
    end

    callback :void_callback, [:pointer], :void
    callback :ice_candidate_callback, %i[string string int pointer], :void
    callback :data_channel_callback, %i[pointer pointer], :void
    callback :message_callback, %i[pointer size_t bool pointer], :void
    callback :state_change_callback, %i[int pointer], :void
    callback :track_callback, %i[int pointer], :void

    attach_function :webrtc_init, [], :int
    attach_function :webrtc_cleanup, [], :void

    attach_function :webrtc_peer_connection_create,
                    [Configuration.by_ref, Error.by_ref], :pointer
    attach_function :webrtc_peer_connection_destroy, [:pointer], :void

    attach_function :webrtc_peer_connection_create_offer,
                    [:pointer, :pointer, Error.by_ref], :int
    attach_function :webrtc_peer_connection_create_answer,
                    [:pointer, :pointer, Error.by_ref], :int

    attach_function :webrtc_peer_connection_set_local_description,
                    [:pointer, :pointer, Error.by_ref], :int
    attach_function :webrtc_peer_connection_set_remote_description,
                    [:pointer, :pointer, Error.by_ref], :int
    attach_function :webrtc_peer_connection_add_ice_candidate,
                    [:pointer, :pointer, Error.by_ref], :int

    attach_function :webrtc_peer_connection_on_ice_candidate,
                    %i[pointer ice_candidate_callback pointer], :void
    attach_function :webrtc_peer_connection_on_connection_state_change,
                    %i[pointer state_change_callback pointer], :void
    attach_function :webrtc_peer_connection_on_ice_connection_state_change,
                    %i[pointer state_change_callback pointer], :void
    attach_function :webrtc_peer_connection_on_ice_gathering_state_change,
                    %i[pointer state_change_callback pointer], :void
    attach_function :webrtc_peer_connection_on_signaling_state_change,
                    %i[pointer state_change_callback pointer], :void
    attach_function :webrtc_peer_connection_on_data_channel,
                    %i[pointer data_channel_callback pointer], :void
    attach_function :webrtc_peer_connection_on_track,
                    %i[pointer track_callback pointer], :void

    attach_function :webrtc_peer_connection_get_signaling_state, [:pointer], :int
    attach_function :webrtc_peer_connection_get_ice_gathering_state, [:pointer], :int
    attach_function :webrtc_peer_connection_get_ice_connection_state, [:pointer], :int
    attach_function :webrtc_peer_connection_get_connection_state, [:pointer], :int
    attach_function :webrtc_peer_connection_add_track,
                    [:pointer, :string, :int, :pointer, Error.by_ref], :int
    attach_function :webrtc_peer_connection_remove_track,
                    [:pointer, :int, Error.by_ref], :int
    attach_function :webrtc_track_get_direction, [:int], :int
    attach_function :webrtc_track_get_kind, [:int], :string

    attach_function :webrtc_peer_connection_create_data_channel,
                    [:pointer, :string, :bool, :int, :int, :string, :bool, :int, Error.by_ref],
                    :pointer

    attach_function :webrtc_data_channel_destroy, [:pointer], :void
    attach_function :webrtc_data_channel_send,
                    [:pointer, :pointer, :size_t, :bool, Error.by_ref], :int
    attach_function :webrtc_data_channel_close, [:pointer], :void
    attach_function :webrtc_data_channel_get_ready_state, [:pointer], :int
    attach_function :webrtc_data_channel_get_label, [:pointer], :string
    attach_function :webrtc_data_channel_get_buffered_amount, [:pointer], :size_t

    attach_function :webrtc_data_channel_on_open,
                    %i[pointer void_callback pointer], :void
    attach_function :webrtc_data_channel_on_message,
                    %i[pointer message_callback pointer], :void
    attach_function :webrtc_data_channel_on_close,
                    %i[pointer void_callback pointer], :void

    attach_function :webrtc_session_description_create,
                    [:string, :string, Error.by_ref], :pointer
    attach_function :webrtc_session_description_destroy, [:pointer], :void
    attach_function :webrtc_session_description_get_type, [:pointer], :string
    attach_function :webrtc_session_description_get_sdp, [:pointer], :string

    attach_function :webrtc_ice_candidate_create,
                    [:string, :string, :int, Error.by_ref], :pointer
    attach_function :webrtc_ice_candidate_destroy, [:pointer], :void
    attach_function :webrtc_ice_candidate_get_candidate, [:pointer], :string
    attach_function :webrtc_ice_candidate_get_sdp_mid, [:pointer], :string
    attach_function :webrtc_ice_candidate_get_sdp_mline_index, [:pointer], :int
  end
end
