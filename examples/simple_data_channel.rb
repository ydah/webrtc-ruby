#!/usr/bin/env ruby
# frozen_string_literal: true

# Simple Data Channel Example
# This example demonstrates creating a data channel between two peers
# using the real libdatachannel WebRTC implementation.

require_relative '../lib/webrtc'

puts '=== WebRTC Ruby DataChannel Example ==='
puts

WebRTC.init

pc1 = WebRTC::RTCPeerConnection.new
pc2 = WebRTC::RTCPeerConnection.new

# Track ICE candidates for exchange after remote descriptions are set
pc1_candidates = []
pc2_candidates = []

pc1.on_ice_candidate do |candidate|
  pc1_candidates << candidate if candidate
end

pc2.on_ice_candidate do |candidate|
  pc2_candidates << candidate if candidate
end

pc2.on_data_channel do |dc|
  puts "PC2: Received data channel: #{dc.label}"
end

# Create data channel on PC1
dc1 = pc1.create_data_channel('chat')
puts "Created data channel: #{dc1.label}"

dc1.on_open do
  puts 'DataChannel opened!'
end

dc1.on_message do |event|
  puts "Received: #{event.data}"
end

# Step 1: PC1 creates offer
offer = pc1.create_offer.await
puts 'Created offer'
puts "  SDP length: #{offer.sdp.length} bytes"

# Step 2: PC1 sets local description
pc1.set_local_description(offer).await
puts 'PC1: Set local description'

# Step 3: PC2 sets remote description (the offer)
pc2.set_remote_description(offer).await
puts 'PC2: Set remote description'

# Step 4: Now exchange ICE candidates (after remote descriptions are set)
puts 'Exchanging ICE candidates...'
pc1_candidates.each do |candidate|
  pc2.add_ice_candidate(candidate).await
rescue StandardError
  nil
end
puts "  Sent #{pc1_candidates.size} candidates from PC1 to PC2"

# NOTE: In a real application, you would wait for the connection to be established
# before sending data. For this demo, we just show the setup.

puts "\nSignaling complete!"
puts "DataChannel state: #{dc1.ready_state}"
puts '  (Channel will open when connection is established)'

# Cleanup
dc1.destroy
pc1.close
pc2.close

WebRTC.cleanup
puts "\nDone!"
