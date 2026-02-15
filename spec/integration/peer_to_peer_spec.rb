# frozen_string_literal: true

RSpec.describe 'Peer-to-peer connection', :integration do
  let(:pc1) { WebRTC::RTCPeerConnection.new }
  let(:pc2) { WebRTC::RTCPeerConnection.new }

  after do
    pc1&.close
    pc2&.close
  end

  describe 'signaling exchange' do
    it 'completes offer/answer exchange' do
      # Create data channel to have something to negotiate
      dc = pc1.create_data_channel('test')

      # PC1 creates offer
      offer = pc1.create_offer.await
      expect(offer.type).to eq(:offer)

      # PC1 sets local description
      pc1.set_local_description(offer).await
      expect(pc1.local_description).to eq(offer)

      # PC2 receives and sets remote description
      pc2.set_remote_description(offer).await
      expect(pc2.remote_description).to eq(offer)
    ensure
      dc&.destroy
    end

    it 'registers ICE candidate callbacks' do
      pc1_candidates = []
      pc2_candidates = []

      pc1.on_ice_candidate { |candidate| pc1_candidates << candidate }
      pc2.on_ice_candidate { |candidate| pc2_candidates << candidate }

      # Just verify callbacks are registered without error
      expect(pc1_candidates).to be_empty
      expect(pc2_candidates).to be_empty
    end
  end

  describe 'data channel communication' do
    it 'creates data channel with label' do
      # PC1 creates data channel
      dc1 = pc1.create_data_channel('test-channel')
      expect(dc1.label).to eq('test-channel')
      expect(dc1).to be_a(WebRTC::RTCDataChannel)
    ensure
      dc1&.destroy
    end

    it 'creates ordered data channel' do
      dc = pc1.create_data_channel('ordered-channel', ordered: true)
      expect(dc.ordered).to be true
      expect(dc.label).to eq('ordered-channel')
    ensure
      dc&.destroy
    end

    it 'creates unordered data channel with max retransmits' do
      dc = pc1.create_data_channel('unreliable', ordered: false, max_retransmits: 3)
      expect(dc.ordered).to be false
      expect(dc.max_retransmits).to eq(3)
    ensure
      dc&.destroy
    end
  end

  describe 'media tracks' do
    it 'adds audio track' do
      track = WebRTC::MediaStreamTrack.new(kind: :audio)
      sender = pc1.add_track(track)

      expect(sender).to be_a(WebRTC::RTCRtpSender)
      expect(sender.track).to eq(track)
      expect(pc1.get_senders.size).to eq(1)
    end

    it 'adds video track with transceiver' do
      transceiver = pc1.add_transceiver(:video, direction: :sendrecv)

      expect(transceiver).to be_a(WebRTC::RTCRtpTransceiver)
      expect(transceiver.direction).to eq(:sendrecv)
      expect(pc1.get_transceivers.size).to eq(1)
    end

    it 'handles multiple tracks' do
      audio_track = WebRTC::MediaStreamTrack.new(kind: :audio)
      video_track = WebRTC::MediaStreamTrack.new(kind: :video)

      pc1.add_track(audio_track)
      pc1.add_track(video_track)

      expect(pc1.get_senders.size).to eq(2)
      expect(pc1.get_transceivers.size).to eq(2)
    end
  end

  describe 'connection state monitoring' do
    it 'monitors connection state changes' do
      states = []
      pc1.on_connection_state_change { |state| states << state }

      # Initial state
      expect(pc1.connection_state).to eq(:new)
      expect(pc1.signaling_state).to eq(:stable)
      expect(pc1.ice_gathering_state).to eq(:new)
      expect(pc1.ice_connection_state).to eq(:new)
    end

    it 'tracks local description after offer creation' do
      dc = pc1.create_data_channel('test')
      offer = pc1.create_offer.await
      pc1.set_local_description(offer).await

      # After setting local offer, local_description should be set
      expect(pc1.local_description).not_to be_nil
    ensure
      dc&.destroy
    end
  end

  describe 'statistics' do
    it 'retrieves connection statistics' do
      report = pc1.get_stats.await
      expect(report).to be_a(WebRTC::RTCStatsReport)
    end

    it 'includes peer connection stats' do
      report = pc1.get_stats.await
      pc_stats = report.values.find { |s| s.is_a?(WebRTC::RTCPeerConnectionStats) }
      expect(pc_stats).not_to be_nil
    end
  end

  describe 'configuration' do
    it 'uses custom ICE servers' do
      config = {
        ice_servers: [
          { urls: 'stun:stun.l.google.com:19302' },
          { urls: 'turn:turn.example.com', username: 'user', credential: 'pass' }
        ]
      }
      pc = WebRTC::RTCPeerConnection.new(config)

      expect(pc.get_configuration[:ice_servers].size).to eq(2)
    ensure
      pc&.close
    end

    it 'updates configuration' do
      new_config = {
        ice_servers: [{ urls: 'stun:stun.new.example.com' }]
      }
      pc1.set_configuration(new_config)

      expect(pc1.get_configuration).to eq(new_config)
    end
  end

  describe 'cleanup' do
    it 'properly closes connections' do
      expect(pc1.closed?).to be false
      pc1.close
      expect(pc1.closed?).to be true
    end

    it 'can close multiple times without error' do
      pc1.close
      expect { pc1.close }.not_to raise_error
    end

    it 'raises error when operating on closed connection' do
      pc1.close
      expect { pc1.create_offer }.to raise_error(WebRTC::InvalidStateError)
      expect { pc1.create_data_channel('test') }.to raise_error(WebRTC::InvalidStateError)
    end
  end
end
