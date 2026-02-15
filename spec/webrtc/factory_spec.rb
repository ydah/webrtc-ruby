# frozen_string_literal: true

RSpec.describe WebRTC::PeerConnectionFactory do
  describe '#create_peer_connection' do
    it 'creates an RTCPeerConnection via the factory' do
      expected = instance_double(WebRTC::RTCPeerConnection)
      allow(WebRTC::RTCPeerConnection).to receive(:new).and_return(expected)

      factory = described_class.new
      result = factory.create_peer_connection(ice_servers: [{ urls: 'stun:stun.example.com' }])

      expect(result).to eq(expected)
      expect(WebRTC::RTCPeerConnection).to have_received(:new)
    end
  end
end

RSpec.describe WebRTC do
  describe '.create_modular_peer_connection_factory' do
    it 'returns a PeerConnectionFactory' do
      factory = described_class.create_modular_peer_connection_factory
      expect(factory).to be_a(WebRTC::PeerConnectionFactory)
    end
  end
end
