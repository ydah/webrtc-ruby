# frozen_string_literal: true

RSpec.describe WebRTC::RTCIceCandidate do
  describe '#initialize' do
    it 'creates an ICE candidate with all properties' do
      ice = described_class.new(
        candidate: 'candidate:1 1 UDP 2122252543 192.168.1.1 12345 typ host',
        sdp_mid: 'data',
        sdp_m_line_index: 0
      )

      expect(ice.candidate).to include('candidate:1')
      expect(ice.sdp_mid).to eq('data')
      expect(ice.sdp_m_line_index).to eq(0)
    end

    it 'accepts camelCase keys' do
      ice = described_class.new(
        candidate: 'candidate:1 1 UDP 2122252543 192.168.1.1 12345 typ host',
        sdpMid: 'audio',
        sdpMLineIndex: 1
      )

      expect(ice.sdp_mid).to eq('audio')
      expect(ice.sdp_m_line_index).to eq(1)
    end
  end

  describe '#to_h' do
    it 'returns a hash with camelCase keys' do
      ice = described_class.new(
        candidate: 'test',
        sdp_mid: 'data',
        sdp_m_line_index: 0
      )

      hash = ice.to_h
      expect(hash[:candidate]).to eq('test')
      expect(hash[:sdpMid]).to eq('data')
      expect(hash[:sdpMLineIndex]).to eq(0)
    end
  end

  describe '#to_ptr' do
    it 'creates a native pointer' do
      ice = described_class.new(
        candidate: 'test',
        sdp_mid: 'data',
        sdp_m_line_index: 0
      )
      ptr = ice.to_ptr
      expect(ptr).not_to be_null
    ensure
      ice&.release
    end
  end
end
