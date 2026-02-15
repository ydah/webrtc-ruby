# frozen_string_literal: true

RSpec.describe WebRTC::RTCStatsReport do
  describe '#initialize' do
    it 'creates an empty report' do
      report = described_class.new
      expect(report.size).to eq(0)
    end

    it 'creates a report with stats' do
      stats = { 'id1' => { type: :peer_connection } }
      report = described_class.new(stats)
      expect(report.size).to eq(1)
    end
  end

  describe '#[]' do
    it 'returns stats by id' do
      stats = { 'id1' => { type: :peer_connection } }
      report = described_class.new(stats)
      expect(report['id1'][:type]).to eq(:peer_connection)
    end
  end

  describe '#each' do
    it 'iterates over stats' do
      stats = { 'id1' => { a: 1 }, 'id2' => { b: 2 } }
      report = described_class.new(stats)

      ids = []
      report.each { |id, _| ids << id }
      expect(ids).to contain_exactly('id1', 'id2')
    end
  end

  describe '#keys' do
    it 'returns all ids' do
      stats = { 'id1' => {}, 'id2' => {} }
      report = described_class.new(stats)
      expect(report.keys).to contain_exactly('id1', 'id2')
    end
  end

  describe '#has?' do
    it 'returns true for existing id' do
      report = described_class.new('id1' => {})
      expect(report.has?('id1')).to be true
    end

    it 'returns false for missing id' do
      report = described_class.new
      expect(report.has?('id1')).to be false
    end
  end
end

RSpec.describe WebRTC::RTCPeerConnectionStats do
  describe '#to_h' do
    it 'returns hash with stats' do
      stats = described_class.new(
        data_channels_opened: 5,
        data_channels_closed: 2
      )
      hash = stats.to_h

      expect(hash[:type]).to eq(:peer_connection)
      expect(hash[:dataChannelsOpened]).to eq(5)
      expect(hash[:dataChannelsClosed]).to eq(2)
    end
  end
end

RSpec.describe WebRTC::RTCInboundRtpStreamStats do
  describe '#to_h' do
    it 'returns hash with inbound stats' do
      stats = described_class.new(
        ssrc: 12_345,
        kind: :audio,
        packets_received: 100,
        bytes_received: 50_000
      )
      hash = stats.to_h

      expect(hash[:type]).to eq(:inbound_rtp)
      expect(hash[:ssrc]).to eq(12_345)
      expect(hash[:packetsReceived]).to eq(100)
      expect(hash[:bytesReceived]).to eq(50_000)
    end
  end
end

RSpec.describe WebRTC::RTCOutboundRtpStreamStats do
  describe '#to_h' do
    it 'returns hash with outbound stats' do
      stats = described_class.new(
        ssrc: 67_890,
        kind: :video,
        packets_sent: 200,
        bytes_sent: 100_000
      )
      hash = stats.to_h

      expect(hash[:type]).to eq(:outbound_rtp)
      expect(hash[:packetsSent]).to eq(200)
      expect(hash[:bytesSent]).to eq(100_000)
    end
  end
end

RSpec.describe WebRTC::RTCDataChannelStats do
  describe '#to_h' do
    it 'returns hash with data channel stats' do
      stats = described_class.new(
        label: 'chat',
        state: :open,
        messages_sent: 10,
        messages_received: 5
      )
      hash = stats.to_h

      expect(hash[:type]).to eq(:data_channel)
      expect(hash[:label]).to eq('chat')
      expect(hash[:messagesSent]).to eq(10)
    end
  end
end
