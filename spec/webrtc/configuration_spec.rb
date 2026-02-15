# frozen_string_literal: true

RSpec.describe WebRTC::RTCConfiguration do
  describe '#initialize' do
    it 'creates with default values' do
      config = described_class.new
      expect(config.ice_transport_policy).to eq(:all)
      expect(config.bundle_policy).to eq(:balanced)
      expect(config.ice_candidate_pool_size).to eq(0)
    end

    it 'accepts ice servers' do
      config = described_class.new(
        ice_servers: [{ urls: 'stun:stun.example.com' }]
      )
      expect(config.ice_servers.size).to eq(1)
    end

    it 'accepts camelCase keys' do
      config = described_class.new(
        iceServers: [{ urls: 'stun:stun.example.com' }],
        iceTransportPolicy: :relay,
        bundlePolicy: :max_bundle
      )
      expect(config.ice_transport_policy).to eq(:relay)
      expect(config.bundle_policy).to eq(:max_bundle)
    end

    it 'raises error for invalid ice_transport_policy' do
      expect do
        described_class.new(ice_transport_policy: :invalid)
      end.to raise_error(WebRTC::InvalidParameterError)
    end

    it 'raises error for invalid bundle_policy' do
      expect do
        described_class.new(bundle_policy: :invalid)
      end.to raise_error(WebRTC::InvalidParameterError)
    end

    it 'raises error for invalid ice_candidate_pool_size' do
      expect do
        described_class.new(ice_candidate_pool_size: 300)
      end.to raise_error(WebRTC::InvalidParameterError)
    end
  end

  describe '#to_h' do
    it 'returns hash with camelCase keys' do
      config = described_class.new(
        ice_servers: [{ urls: 'stun:stun.example.com' }],
        ice_transport_policy: :relay
      )
      hash = config.to_h

      expect(hash[:iceTransportPolicy]).to eq(:relay)
      expect(hash[:iceServers]).to be_an(Array)
    end
  end
end

RSpec.describe WebRTC::RTCIceServer do
  describe '#initialize' do
    it 'accepts string url' do
      server = described_class.new(urls: 'stun:stun.example.com')
      expect(server.urls).to eq(['stun:stun.example.com'])
    end

    it 'accepts array of urls' do
      server = described_class.new(urls: ['stun:stun1.example.com', 'stun:stun2.example.com'])
      expect(server.urls.size).to eq(2)
    end

    it 'accepts TURN server with credentials' do
      server = described_class.new(
        urls: 'turn:turn.example.com',
        username: 'user',
        credential: 'pass'
      )
      expect(server.username).to eq('user')
      expect(server.credential).to eq('pass')
    end

    it 'raises error for empty urls' do
      expect do
        described_class.new(urls: [])
      end.to raise_error(WebRTC::InvalidParameterError)
    end

    it 'raises error for invalid url scheme' do
      expect do
        described_class.new(urls: 'http://example.com')
      end.to raise_error(WebRTC::InvalidParameterError)
    end
  end

  describe '#to_h' do
    it 'returns hash' do
      server = described_class.new(
        urls: 'stun:stun.example.com',
        username: 'user',
        credential: 'pass'
      )
      hash = server.to_h

      expect(hash[:urls]).to eq(['stun:stun.example.com'])
      expect(hash[:username]).to eq('user')
      expect(hash[:credential]).to eq('pass')
    end
  end
end
