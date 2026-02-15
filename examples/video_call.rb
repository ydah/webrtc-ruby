#!/usr/bin/env ruby
# frozen_string_literal: true

# WebRTC Connection Example
# This example demonstrates a WebRTC connection between two peers
# with data channel and DTMF support simulation.

require_relative '../lib/webrtc'

puts '=== WebRTC Ruby Connection Example ==='
puts

# Initialize WebRTC
WebRTC.init

# Create two peer connections (simulating caller and callee)
caller_config = {
  ice_servers: [
    { urls: 'stun:stun.l.google.com:19302' }
  ]
}

caller_pc = WebRTC::RTCPeerConnection.new(caller_config)
callee_pc = WebRTC::RTCPeerConnection.new(caller_config)

puts 'Created peer connections'

# Set up ICE candidate exchange
caller_ice_candidates = []
callee_ice_candidates = []

caller_pc.on_ice_candidate do |candidate|
  caller_ice_candidates << candidate if candidate
end

callee_pc.on_ice_candidate do |candidate|
  callee_ice_candidates << candidate if candidate
end

# Monitor connection states
caller_pc.on_connection_state_change do |state|
  puts "Caller connection state: #{state}"
end

callee_pc.on_connection_state_change do |state|
  puts "Callee connection state: #{state}"
end

# Create data channel for signaling/messaging
puts "\nCreating data channel..."
data_channel = caller_pc.create_data_channel('messaging', ordered: true)
puts "  Data channel created: #{data_channel.label}"

data_channel.on_open do
  puts '  Data channel opened!'
end

data_channel.on_message do |event|
  puts "  Received message: #{event.data}"
end

# Set up callee to receive data channels
callee_pc.on_data_channel do |dc|
  puts "Callee received data channel: #{dc.label}"
  dc.on_message do |event|
    puts "Callee received: #{event.data}"
  end
end

# Perform signaling
puts "\n=== Signaling Exchange ==="

# 1. Caller creates offer
puts "\n1. Caller creates offer..."
offer = caller_pc.create_offer.await
puts "   Offer type: #{offer.type}"
puts "   SDP length: #{offer.sdp.length} bytes"

# 2. Caller sets local description
puts "\n2. Caller sets local description..."
caller_pc.set_local_description(offer).await
puts '   Local description set'

# 3. Callee receives and sets remote description
puts "\n3. Callee sets remote description..."
callee_pc.set_remote_description(offer).await
puts '   Remote description set'

# 4. Exchange ICE candidates
puts "\n4. Exchanging ICE candidates..."
caller_ice_candidates.each do |candidate|
  callee_pc.add_ice_candidate(candidate).await
rescue StandardError
  nil
end
puts "   Sent #{caller_ice_candidates.size} candidates from caller to callee"

callee_ice_candidates.each do |candidate|
  caller_pc.add_ice_candidate(candidate).await
rescue StandardError
  nil
end
puts "   Sent #{callee_ice_candidates.size} candidates from callee to caller"

# Check status
puts "\n=== Connection Status ==="
puts "Caller signaling state: #{caller_pc.signaling_state}"
puts "Callee signaling state: #{callee_pc.signaling_state}"
puts "Data channel state: #{data_channel.ready_state}"

# Simulate DTMF (audio track simulation)
puts "\n=== DTMF Simulation ==="
audio_track = WebRTC::MediaStreamTrack.new(kind: :audio, label: 'virtual-audio')
sender = WebRTC::RTCRtpSender.new(track: audio_track)

if sender.dtmf
  dtmf = sender.dtmf
  puts "DTMF available: #{dtmf.can_insert_dtmf?}"

  if dtmf.can_insert_dtmf?
    dtmf.on_tone_change do |event|
      puts "  Playing tone: #{event.tone}"
    end

    puts 'Sending DTMF tones: 123#'
    dtmf.insert_dtmf('123#', duration: 100, inter_tone_gap: 70)
  end
end

# Get statistics
puts "\n=== Connection Statistics ==="
stats = caller_pc.get_stats.await
puts "Stats entries: #{stats.size}"
stats.each do |id, stat|
  case stat
  when WebRTC::RTCPeerConnectionStats
    puts '  PeerConnection Stats:'
    puts "    Data channels opened: #{stat.data_channels_opened}"
  when WebRTC::RTCTransportStats
    puts '  Transport Stats:'
    puts "    Bytes sent: #{stat.bytes_sent}"
  end
end

# Cleanup
puts "\n=== Cleanup ==="
data_channel.destroy
caller_pc.close
callee_pc.close
WebRTC.cleanup

puts "\nExample completed!"
