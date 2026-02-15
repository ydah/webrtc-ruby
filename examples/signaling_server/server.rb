#!/usr/bin/env ruby
# frozen_string_literal: true

# WebRTC Signaling Server Example
#
# This is a conceptual example showing how to implement
# a WebRTC signaling server using WebSockets.
#
# In a real application, you would use a WebSocket library
# like 'faye-websocket' or 'websocket-eventmachine-server'.
#
# Usage:
#   gem install faye-websocket puma
#   ruby server.rb

require 'json'

# Simulated signaling server logic
class SignalingServer
  def initialize
    @rooms = {}
    @clients = {}
  end

  # Handle incoming WebSocket message
  def handle_message(client_id, message)
    data = JSON.parse(message)
    room_id = data['room']

    case data['type']
    when 'join'
      join_room(client_id, room_id)

    when 'offer'
      # Forward offer to other peer in room
      forward_to_peer(client_id, room_id, {
                        type: 'offer',
                        sdp: data['sdp']
                      })

    when 'answer'
      # Forward answer to other peer in room
      forward_to_peer(client_id, room_id, {
                        type: 'answer',
                        sdp: data['sdp']
                      })

    when 'ice-candidate'
      # Forward ICE candidate to other peer
      forward_to_peer(client_id, room_id, {
                        type: 'ice-candidate',
                        candidate: data['candidate'],
                        sdpMid: data['sdpMid'],
                        sdpMLineIndex: data['sdpMLineIndex']
                      })

    when 'leave'
      leave_room(client_id, room_id)
    end
  end

  private

  def join_room(client_id, room_id)
    @rooms[room_id] ||= []
    @rooms[room_id] << client_id
    @clients[client_id] = room_id

    # Notify if room has 2 peers (ready to connect)
    return unless @rooms[room_id].size == 2

    # Tell the first peer to create an offer
    first_peer = @rooms[room_id].first
    send_to_client(first_peer, { type: 'ready' })
  end

  def leave_room(client_id, room_id)
    @rooms[room_id]&.delete(client_id)
    @clients.delete(client_id)

    # Notify remaining peer
    @rooms[room_id]&.each do |peer_id|
      send_to_client(peer_id, { type: 'peer-left' })
    end
  end

  def forward_to_peer(from_client_id, room_id, message)
    @rooms[room_id]&.each do |peer_id|
      next if peer_id == from_client_id

      send_to_client(peer_id, message)
    end
  end

  def send_to_client(client_id, message)
    # In a real implementation, this would send via WebSocket
    puts "Sending to #{client_id}: #{message.to_json}"
  end
end

# Example client-side pseudocode (would run in browser or Ruby client):
#
# class WebRTCClient
#   def initialize(signaling_url, room_id)
#     @room_id = room_id
#     @pc = WebRTC::RTCPeerConnection.new
#
#     # Connect to signaling server
#     @ws = WebSocket.new(signaling_url)
#
#     # Set up ICE candidate handling
#     @pc.on_ice_candidate do |candidate|
#       @ws.send({
#         type: 'ice-candidate',
#         room: @room_id,
#         candidate: candidate.candidate,
#         sdpMid: candidate.sdp_mid,
#         sdpMLineIndex: candidate.sdp_m_line_index
#       }.to_json)
#     end
#
#     # Handle signaling messages
#     @ws.on_message do |msg|
#       data = JSON.parse(msg)
#       handle_signaling(data)
#     end
#   end
#
#   def join
#     @ws.send({ type: 'join', room: @room_id }.to_json)
#   end
#
#   def handle_signaling(data)
#     case data['type']
#     when 'ready'
#       # We're the initiator, create offer
#       create_and_send_offer
#
#     when 'offer'
#       # Received offer, create answer
#       @pc.set_remote_description(type: :offer, sdp: data['sdp']).await
#       answer = @pc.create_answer.await
#       @pc.set_local_description(answer).await
#
#       @ws.send({
#         type: 'answer',
#         room: @room_id,
#         sdp: answer.sdp
#       }.to_json)
#
#     when 'answer'
#       @pc.set_remote_description(type: :answer, sdp: data['sdp']).await
#
#     when 'ice-candidate'
#       candidate = WebRTC::RTCIceCandidate.new(
#         candidate: data['candidate'],
#         sdp_mid: data['sdpMid'],
#         sdp_m_line_index: data['sdpMLineIndex']
#       )
#       @pc.add_ice_candidate(candidate).await
#     end
#   end
#
#   def create_and_send_offer
#     offer = @pc.create_offer.await
#     @pc.set_local_description(offer).await
#
#     @ws.send({
#       type: 'offer',
#       room: @room_id,
#       sdp: offer.sdp
#     }.to_json)
#   end
# end

if __FILE__ == $0
  puts 'WebRTC Signaling Server Example'
  puts '================================'
  puts
  puts 'This is a conceptual example showing signaling server logic.'
  puts 'In production, use with faye-websocket or similar WebSocket library.'
  puts
  puts 'Example signaling flow:'
  puts "1. Client A joins room 'test'"
  puts "2. Client B joins room 'test'"
  puts '3. Server tells Client A to create offer'
  puts '4. Client A sends offer to server'
  puts '5. Server forwards offer to Client B'
  puts '6. Client B creates and sends answer'
  puts '7. Server forwards answer to Client A'
  puts '8. Both clients exchange ICE candidates via server'
  puts '9. P2P connection established!'

  # Demo
  server = SignalingServer.new
  server.handle_message('client_a', '{"type":"join","room":"test"}')
  server.handle_message('client_b', '{"type":"join","room":"test"}')
  server.handle_message('client_a', '{"type":"offer","room":"test","sdp":"v=0..."}')
  server.handle_message('client_b', '{"type":"answer","room":"test","sdp":"v=0..."}')
end
