#ifndef WEBRTC_RUBY_H
#define WEBRTC_RUBY_H

#include <stdint.h>
#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef _WIN32
  #ifdef WEBRTC_RUBY_BUILDING
    #define WEBRTC_RUBY_API __declspec(dllexport)
  #else
    #define WEBRTC_RUBY_API __declspec(dllimport)
  #endif
#else
  #define WEBRTC_RUBY_API __attribute__((visibility("default")))
#endif

typedef struct webrtc_peer_connection* webrtc_peer_connection_t;
typedef struct webrtc_data_channel* webrtc_data_channel_t;
typedef struct webrtc_session_description* webrtc_session_description_t;
typedef struct webrtc_ice_candidate* webrtc_ice_candidate_t;

typedef struct {
    int code;
    const char* message;
} webrtc_error_t;

typedef struct {
    const char** ice_servers;
    size_t ice_servers_count;
    const char* ice_transport_policy;
    const char* bundle_policy;
    const char* rtcp_mux_policy;
    bool enable_ice_tcp;
    bool enable_ice_udp_mux;
    bool disable_auto_negotiation;
    bool force_media_transport;
    int mtu;
    int max_message_size;
} webrtc_configuration_t;

typedef void (*webrtc_void_callback)(void* user_data);
typedef void (*webrtc_ice_candidate_callback)(const char* candidate,
                                              const char* sdp_mid,
                                              int sdp_mline_index,
                                              void* user_data);
typedef void (*webrtc_data_channel_callback)(webrtc_data_channel_t dc,
                                             void* user_data);
typedef void (*webrtc_message_callback)(const uint8_t* data,
                                        size_t length,
                                        bool is_binary,
                                        void* user_data);
typedef void (*webrtc_state_change_callback)(int state, void* user_data);
typedef void (*webrtc_track_callback)(int track_id, void* user_data);

WEBRTC_RUBY_API int webrtc_init(void);
WEBRTC_RUBY_API void webrtc_cleanup(void);

WEBRTC_RUBY_API webrtc_peer_connection_t webrtc_peer_connection_create(
    const webrtc_configuration_t* config,
    webrtc_error_t* error);
WEBRTC_RUBY_API void webrtc_peer_connection_destroy(webrtc_peer_connection_t pc);

WEBRTC_RUBY_API int webrtc_peer_connection_create_offer(
    webrtc_peer_connection_t pc,
    webrtc_session_description_t* out_sdp,
    webrtc_error_t* error);

WEBRTC_RUBY_API int webrtc_peer_connection_create_answer(
    webrtc_peer_connection_t pc,
    webrtc_session_description_t* out_sdp,
    webrtc_error_t* error);

WEBRTC_RUBY_API int webrtc_peer_connection_set_local_description(
    webrtc_peer_connection_t pc,
    webrtc_session_description_t sdp,
    webrtc_error_t* error);

WEBRTC_RUBY_API int webrtc_peer_connection_set_remote_description(
    webrtc_peer_connection_t pc,
    webrtc_session_description_t sdp,
    webrtc_error_t* error);

WEBRTC_RUBY_API int webrtc_peer_connection_add_ice_candidate(
    webrtc_peer_connection_t pc,
    webrtc_ice_candidate_t candidate,
    webrtc_error_t* error);

WEBRTC_RUBY_API void webrtc_peer_connection_on_ice_candidate(
    webrtc_peer_connection_t pc,
    webrtc_ice_candidate_callback callback,
    void* user_data);

WEBRTC_RUBY_API void webrtc_peer_connection_on_connection_state_change(
    webrtc_peer_connection_t pc,
    webrtc_state_change_callback callback,
    void* user_data);

WEBRTC_RUBY_API void webrtc_peer_connection_on_ice_connection_state_change(
    webrtc_peer_connection_t pc,
    webrtc_state_change_callback callback,
    void* user_data);

WEBRTC_RUBY_API void webrtc_peer_connection_on_ice_gathering_state_change(
    webrtc_peer_connection_t pc,
    webrtc_state_change_callback callback,
    void* user_data);

WEBRTC_RUBY_API void webrtc_peer_connection_on_signaling_state_change(
    webrtc_peer_connection_t pc,
    webrtc_state_change_callback callback,
    void* user_data);

WEBRTC_RUBY_API void webrtc_peer_connection_on_data_channel(
    webrtc_peer_connection_t pc,
    webrtc_data_channel_callback callback,
    void* user_data);

WEBRTC_RUBY_API void webrtc_peer_connection_on_track(
    webrtc_peer_connection_t pc,
    webrtc_track_callback callback,
    void* user_data);

WEBRTC_RUBY_API int webrtc_peer_connection_get_signaling_state(
    webrtc_peer_connection_t pc);
WEBRTC_RUBY_API int webrtc_peer_connection_get_ice_gathering_state(
    webrtc_peer_connection_t pc);
WEBRTC_RUBY_API int webrtc_peer_connection_get_ice_connection_state(
    webrtc_peer_connection_t pc);
WEBRTC_RUBY_API int webrtc_peer_connection_get_connection_state(
    webrtc_peer_connection_t pc);

WEBRTC_RUBY_API int webrtc_peer_connection_add_track(
    webrtc_peer_connection_t pc,
    const char* kind,
    int direction,
    int* out_track_id,
    webrtc_error_t* error);

WEBRTC_RUBY_API int webrtc_peer_connection_remove_track(
    webrtc_peer_connection_t pc,
    int track_id,
    webrtc_error_t* error);

WEBRTC_RUBY_API int webrtc_track_get_direction(int track_id);
WEBRTC_RUBY_API const char* webrtc_track_get_kind(int track_id);

WEBRTC_RUBY_API webrtc_data_channel_t webrtc_peer_connection_create_data_channel(
    webrtc_peer_connection_t pc,
    const char* label,
    bool ordered,
    int max_retransmits,
    int max_packet_life_time,
    const char* protocol,
    bool negotiated,
    int id,
    webrtc_error_t* error);

WEBRTC_RUBY_API void webrtc_data_channel_destroy(webrtc_data_channel_t dc);
WEBRTC_RUBY_API int webrtc_data_channel_send(webrtc_data_channel_t dc,
                                             const uint8_t* data,
                                             size_t length,
                                             bool is_binary,
                                             webrtc_error_t* error);
WEBRTC_RUBY_API void webrtc_data_channel_close(webrtc_data_channel_t dc);
WEBRTC_RUBY_API int webrtc_data_channel_get_ready_state(webrtc_data_channel_t dc);
WEBRTC_RUBY_API const char* webrtc_data_channel_get_label(webrtc_data_channel_t dc);
WEBRTC_RUBY_API size_t webrtc_data_channel_get_buffered_amount(webrtc_data_channel_t dc);

WEBRTC_RUBY_API void webrtc_data_channel_on_open(webrtc_data_channel_t dc,
                                                  webrtc_void_callback callback,
                                                  void* user_data);
WEBRTC_RUBY_API void webrtc_data_channel_on_message(webrtc_data_channel_t dc,
                                                     webrtc_message_callback callback,
                                                     void* user_data);
WEBRTC_RUBY_API void webrtc_data_channel_on_close(webrtc_data_channel_t dc,
                                                   webrtc_void_callback callback,
                                                   void* user_data);

WEBRTC_RUBY_API webrtc_session_description_t webrtc_session_description_create(
    const char* type,
    const char* sdp,
    webrtc_error_t* error);
WEBRTC_RUBY_API void webrtc_session_description_destroy(
    webrtc_session_description_t sd);
WEBRTC_RUBY_API const char* webrtc_session_description_get_type(
    webrtc_session_description_t sd);
WEBRTC_RUBY_API const char* webrtc_session_description_get_sdp(
    webrtc_session_description_t sd);

WEBRTC_RUBY_API webrtc_ice_candidate_t webrtc_ice_candidate_create(
    const char* candidate,
    const char* sdp_mid,
    int sdp_mline_index,
    webrtc_error_t* error);
WEBRTC_RUBY_API void webrtc_ice_candidate_destroy(webrtc_ice_candidate_t ic);
WEBRTC_RUBY_API const char* webrtc_ice_candidate_get_candidate(
    webrtc_ice_candidate_t ic);
WEBRTC_RUBY_API const char* webrtc_ice_candidate_get_sdp_mid(
    webrtc_ice_candidate_t ic);
WEBRTC_RUBY_API int webrtc_ice_candidate_get_sdp_mline_index(
    webrtc_ice_candidate_t ic);

#ifdef __cplusplus
}
#endif

#endif
