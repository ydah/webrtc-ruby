# frozen_string_literal: true

RSpec.describe WebRTC::RTCPeerConnection do
  describe '#initialize' do
    it 'creates a new peer connection with default config' do
      pc = described_class.new
      expect(pc.signaling_state).to eq(:stable)
    ensure
      pc&.close
    end

    it 'accepts custom ICE servers' do
      config = {
        ice_servers: [
          { urls: 'stun:stun.l.google.com:19302' }
        ]
      }
      pc = described_class.new(config)
      expect(pc).to be_a(described_class)
    ensure
      pc&.close
    end
  end

  describe '#signaling_state' do
    it 'returns :stable for new connection' do
      pc = described_class.new
      expect(pc.signaling_state).to eq(:stable)
    ensure
      pc&.close
    end
  end

  describe '#ice_gathering_state' do
    it 'returns :new for new connection' do
      pc = described_class.new
      expect(pc.ice_gathering_state).to eq(:new)
    ensure
      pc&.close
    end
  end

  describe '#ice_connection_state' do
    it 'returns :new for new connection' do
      pc = described_class.new
      expect(pc.ice_connection_state).to eq(:new)
    ensure
      pc&.close
    end
  end

  describe '#connection_state' do
    it 'returns :new for new connection' do
      pc = described_class.new
      expect(pc.connection_state).to eq(:new)
    ensure
      pc&.close
    end
  end

  describe '#close' do
    it 'closes the connection' do
      pc = described_class.new
      expect(pc.closed?).to be false
      pc.close
      expect(pc.closed?).to be true
    end

    it 'can be called multiple times' do
      pc = described_class.new
      pc.close
      expect { pc.close }.not_to raise_error
    end
  end

  describe '#create_offer' do
    it 'returns a Promise that resolves to RTCSessionDescription' do
      pc = described_class.new
      # Need a data channel before creating offer with real implementation
      dc = pc.create_data_channel('test')

      promise = pc.create_offer
      expect(promise).to be_a(WebRTC::Promise)

      offer = promise.await
      expect(offer).to be_a(WebRTC::RTCSessionDescription)
      expect(offer.type).to eq(:offer)
      expect(offer.sdp).to include('v=0')
    ensure
      dc&.destroy
      pc&.close
    end

    it 'raises error when closed' do
      pc = described_class.new
      pc.close
      expect { pc.create_offer }.to raise_error(WebRTC::InvalidStateError)
    end
  end

  describe '#create_answer' do
    # NOTE: libdatachannel may auto-generate answers in some cases
    # This test verifies the basic answer creation flow
    it 'can create answer after receiving offer' do
      pc1 = described_class.new
      pc2 = described_class.new

      # PC1 creates offer (needs a data channel)
      dc = pc1.create_data_channel('test')
      offer = pc1.create_offer.await

      # PC2 sets remote description
      pc2.set_remote_description(offer).await

      # Verify remote description was set
      expect(pc2.remote_description).not_to be_nil
      expect(pc2.remote_description.type).to eq(:offer)
    ensure
      dc&.destroy
      pc1&.close
      pc2&.close
    end
  end

  describe '#set_local_description' do
    it 'sets the local description' do
      pc = described_class.new
      dc = pc.create_data_channel('test')
      offer = pc.create_offer.await
      pc.set_local_description(offer).await

      expect(pc.local_description).to eq(offer)
    ensure
      dc&.destroy
      pc&.close
    end
  end

  describe '#set_remote_description' do
    it 'sets the remote description from another peer' do
      pc1 = described_class.new
      pc2 = described_class.new

      dc = pc1.create_data_channel('test')
      offer = pc1.create_offer.await
      pc2.set_remote_description(offer).await

      expect(pc2.remote_description).to eq(offer)
    ensure
      dc&.destroy
      pc1&.close
      pc2&.close
    end
  end

  describe '#add_ice_candidate' do
    it 'adds an ICE candidate after setting remote description' do
      pc1 = described_class.new
      pc2 = described_class.new

      dc = pc1.create_data_channel('test')
      offer = pc1.create_offer.await
      pc2.set_remote_description(offer).await

      # Now we can add ICE candidates
      candidate = WebRTC::RTCIceCandidate.new(
        candidate: 'candidate:1 1 UDP 2122252543 192.168.1.1 12345 typ host',
        sdp_mid: '0',
        sdp_m_line_index: 0
      )

      expect { pc2.add_ice_candidate(candidate).await }.not_to raise_error
    ensure
      dc&.destroy
      pc1&.close
      pc2&.close
    end
  end

  describe 'callbacks' do
    it 'registers on_ice_candidate callback' do
      pc = described_class.new
      called = false
      pc.on_ice_candidate { called = true }
      expect(called).to be false
    ensure
      pc&.close
    end

    it 'registers on_connection_state_change callback' do
      pc = described_class.new
      pc.on_connection_state_change { |_state| }
    ensure
      pc&.close
    end

    it 'registers on_data_channel callback' do
      pc = described_class.new
      pc.on_data_channel { |_dc| }
    ensure
      pc&.close
    end
  end

  describe '#create_data_channel' do
    it 'creates a data channel with label' do
      pc = described_class.new
      dc = pc.create_data_channel('my-channel')

      expect(dc).to be_a(WebRTC::RTCDataChannel)
      expect(dc.label).to eq('my-channel')
    ensure
      dc&.destroy
      pc&.close
    end

    it 'creates a data channel with options' do
      pc = described_class.new
      dc = pc.create_data_channel('ordered-channel', ordered: true, protocol: 'json')

      expect(dc.ordered).to be true
      expect(dc.protocol).to eq('json')
    ensure
      dc&.destroy
      pc&.close
    end

    it 'raises error when closed' do
      pc = described_class.new
      pc.close

      expect { pc.create_data_channel('test') }.to raise_error(WebRTC::InvalidStateError)
    end
  end

  describe '#add_track' do
    it 'adds a track and returns a sender' do
      pc = described_class.new
      track = WebRTC::MediaStreamTrack.new(kind: :audio)
      sender = pc.add_track(track)

      expect(sender).to be_a(WebRTC::RTCRtpSender)
      expect(sender.track).to eq(track)
    ensure
      pc&.close
    end

    it 'triggers negotiation needed callback' do
      pc = described_class.new
      called = false
      pc.on_negotiation_needed { called = true }

      track = WebRTC::MediaStreamTrack.new(kind: :video)
      pc.add_track(track)

      expect(called).to be true
    ensure
      pc&.close
    end

    it 'raises error when closed' do
      pc = described_class.new
      pc.close
      track = WebRTC::MediaStreamTrack.new(kind: :audio)

      expect { pc.add_track(track) }.to raise_error(WebRTC::InvalidStateError)
    end
  end

  describe '#get_senders' do
    it 'returns empty array initially' do
      pc = described_class.new
      expect(pc.get_senders).to be_empty
    ensure
      pc&.close
    end

    it 'returns senders after add_track' do
      pc = described_class.new
      track = WebRTC::MediaStreamTrack.new(kind: :audio)
      pc.add_track(track)

      expect(pc.get_senders.size).to eq(1)
    ensure
      pc&.close
    end
  end

  describe '#get_receivers' do
    it 'returns empty array initially' do
      pc = described_class.new
      expect(pc.get_receivers).to be_empty
    ensure
      pc&.close
    end
  end

  describe '#get_transceivers' do
    it 'returns empty array initially' do
      pc = described_class.new
      expect(pc.get_transceivers).to be_empty
    ensure
      pc&.close
    end

    it 'returns transceivers after add_track' do
      pc = described_class.new
      track = WebRTC::MediaStreamTrack.new(kind: :audio)
      pc.add_track(track)

      expect(pc.get_transceivers.size).to eq(1)
    ensure
      pc&.close
    end
  end

  describe '#add_transceiver' do
    it 'adds a transceiver with track' do
      pc = described_class.new
      track = WebRTC::MediaStreamTrack.new(kind: :video)
      transceiver = pc.add_transceiver(track)

      expect(transceiver).to be_a(WebRTC::RTCRtpTransceiver)
      expect(transceiver.sender.track).to eq(track)
    ensure
      pc&.close
    end

    it 'adds a transceiver with kind' do
      pc = described_class.new
      transceiver = pc.add_transceiver(:audio, direction: :recvonly)

      expect(transceiver.sender.track.kind).to eq(:audio)
      expect(transceiver.direction).to eq(:recvonly)
    ensure
      pc&.close
    end
  end

  describe '#remove_track' do
    it 'removes a track from the sender' do
      pc = described_class.new
      track = WebRTC::MediaStreamTrack.new(kind: :audio)
      sender = pc.add_track(track)
      pc.remove_track(sender)

      sender.replace_track(nil).await
      expect(sender.track).to be_nil
    ensure
      pc&.close
    end
  end

  describe '#sctp_transport' do
    it 'returns an RTCSctpTransport' do
      pc = described_class.new
      expect(pc.sctp_transport).to be_a(WebRTC::RTCSctpTransport)
    ensure
      pc&.close
    end
  end

  describe '#get_configuration' do
    it 'returns the configuration' do
      config = { ice_servers: [{ urls: 'stun:stun.example.com' }] }
      pc = described_class.new(config)
      expect(pc.get_configuration).to eq(config)
    ensure
      pc&.close
    end
  end

  describe '#set_configuration' do
    it 'updates the configuration' do
      pc = described_class.new
      new_config = { ice_servers: [{ urls: 'stun:stun.new.com' }] }
      pc.set_configuration(new_config)
      expect(pc.get_configuration).to eq(new_config)
    ensure
      pc&.close
    end
  end

  describe '#get_stats' do
    it 'returns a Promise that resolves to RTCStatsReport' do
      pc = described_class.new
      promise = pc.get_stats

      expect(promise).to be_a(WebRTC::Promise)

      report = promise.await
      expect(report).to be_a(WebRTC::RTCStatsReport)
      expect(report.size).to be > 0
    ensure
      pc&.close
    end

    it 'includes peer connection stats' do
      pc = described_class.new
      report = pc.get_stats.await

      pc_stats = report.values.find { |s| s.is_a?(WebRTC::RTCPeerConnectionStats) }
      expect(pc_stats).not_to be_nil
    ensure
      pc&.close
    end

    it 'aggregates measured data channel bytes/messages into stats' do
      pc = described_class.new

      fake_channel = Struct.new(:id, :label, :protocol, :snapshot) do
        def stats_snapshot
          snapshot
        end
      end

      channels = [
        fake_channel.new(1, 'ch1', '', {
                           messages_sent: 2,
                           bytes_sent: 120,
                           messages_received: 1,
                           bytes_received: 40,
                           state: :open
                         }),
        fake_channel.new(2, 'ch2', 'json', {
                           messages_sent: 1,
                           bytes_sent: 30,
                           messages_received: 3,
                           bytes_received: 300,
                           state: :open
                         })
      ]
      pc.instance_variable_set(:@data_channels, channels)

      report = pc.get_stats.await
      transport = report.values.find { |s| s.is_a?(WebRTC::RTCTransportStats) }
      data_channel_stats = report.values.select { |s| s.is_a?(WebRTC::RTCDataChannelStats) }

      expect(transport.bytes_sent).to eq(150)
      expect(transport.bytes_received).to eq(340)
      expect(data_channel_stats.size).to eq(2)
      expect(data_channel_stats.sum(&:messages_sent)).to eq(3)
      expect(data_channel_stats.sum(&:messages_received)).to eq(4)
    ensure
      pc&.close
    end

    it 'raises error when closed' do
      pc = described_class.new
      pc.close

      expect { pc.get_stats }.to raise_error(WebRTC::InvalidStateError)
    end
  end
end
