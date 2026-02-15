# frozen_string_literal: true

RSpec.describe WebRTC::RTCIceTransport do
  describe '#initialize' do
    it 'creates with default state' do
      transport = described_class.new
      expect(transport.state).to eq(:new)
      expect(transport.gathering_state).to eq(:new)
    end
  end

  describe '#state' do
    it 'returns the current state' do
      transport = described_class.new
      expect(described_class::STATES).to include(transport.state)
    end
  end

  describe '#get_local_candidates' do
    it 'returns empty array initially' do
      transport = described_class.new
      expect(transport.get_local_candidates).to be_empty
    end
  end

  describe '#get_remote_candidates' do
    it 'returns empty array initially' do
      transport = described_class.new
      expect(transport.get_remote_candidates).to be_empty
    end
  end

  describe '#get_selected_candidate_pair' do
    it 'returns nil when no candidates' do
      transport = described_class.new
      expect(transport.get_selected_candidate_pair).to be_nil
    end
  end

  describe 'callbacks' do
    it 'registers on_state_change callback' do
      transport = described_class.new
      transport.on_state_change {}
    end

    it 'registers on_gathering_state_change callback' do
      transport = described_class.new
      transport.on_gathering_state_change {}
    end
  end
end

RSpec.describe WebRTC::RTCDtlsTransport do
  describe '#initialize' do
    it 'creates with default state' do
      transport = described_class.new
      expect(transport.state).to eq(:new)
    end

    it 'has an ice_transport' do
      transport = described_class.new
      expect(transport.ice_transport).to be_a(WebRTC::RTCIceTransport)
    end
  end

  describe '#state' do
    it 'returns the current state' do
      transport = described_class.new
      expect(described_class::STATES).to include(transport.state)
    end
  end

  describe '#get_remote_certificates' do
    it 'returns empty array initially' do
      transport = described_class.new
      expect(transport.get_remote_certificates).to be_empty
    end
  end

  describe 'callbacks' do
    it 'registers on_state_change callback' do
      transport = described_class.new
      transport.on_state_change {}
    end

    it 'registers on_error callback' do
      transport = described_class.new
      transport.on_error {}
    end
  end
end

RSpec.describe WebRTC::RTCSctpTransport do
  describe '#initialize' do
    it 'creates with connecting state' do
      transport = described_class.new
      expect(transport.state).to eq(:connecting)
    end

    it 'has a dtls transport' do
      transport = described_class.new
      expect(transport.transport).to be_a(WebRTC::RTCDtlsTransport)
    end
  end

  describe '#max_message_size' do
    it 'returns default max message size' do
      transport = described_class.new
      expect(transport.max_message_size).to eq(262_144)
    end

    it 'accepts custom max message size' do
      transport = described_class.new(max_message_size: 65_536)
      expect(transport.max_message_size).to eq(65_536)
    end
  end

  describe '#max_channels' do
    it 'returns default max channels' do
      transport = described_class.new
      expect(transport.max_channels).to eq(65_535)
    end
  end

  describe 'callbacks' do
    it 'registers on_state_change callback' do
      transport = described_class.new
      transport.on_state_change {}
    end
  end
end

RSpec.describe WebRTC::RTCIceCandidatePair do
  describe '#initialize' do
    it 'creates a candidate pair' do
      local = WebRTC::RTCIceCandidate.new(candidate: 'local', sdp_mid: '0', sdp_m_line_index: 0)
      remote = WebRTC::RTCIceCandidate.new(candidate: 'remote', sdp_mid: '0', sdp_m_line_index: 0)

      pair = described_class.new(local: local, remote: remote)
      expect(pair.local).to eq(local)
      expect(pair.remote).to eq(remote)
    end
  end
end

RSpec.describe WebRTC::RTCIceParameters do
  describe '#to_h' do
    it 'returns hash with camelCase keys' do
      params = described_class.new(username_fragment: 'abc', password: 'xyz')
      hash = params.to_h

      expect(hash[:usernameFragment]).to eq('abc')
      expect(hash[:password]).to eq('xyz')
    end
  end
end

RSpec.describe WebRTC::RTCDtlsFingerprint do
  describe '#to_h' do
    it 'returns hash' do
      fp = described_class.new(algorithm: 'sha-256', value: 'AA:BB:CC')
      hash = fp.to_h

      expect(hash[:algorithm]).to eq('sha-256')
      expect(hash[:value]).to eq('AA:BB:CC')
    end
  end
end
