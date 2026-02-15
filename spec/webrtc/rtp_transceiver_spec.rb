# frozen_string_literal: true

RSpec.describe WebRTC::RTCRtpTransceiver do
  describe '#initialize' do
    it 'creates a transceiver with default direction' do
      transceiver = described_class.new
      expect(transceiver.direction).to eq(:sendrecv)
    end

    it 'accepts custom direction' do
      transceiver = described_class.new(direction: :recvonly)
      expect(transceiver.direction).to eq(:recvonly)
    end
  end

  describe '#sender' do
    it 'returns an RTCRtpSender' do
      transceiver = described_class.new
      expect(transceiver.sender).to be_a(WebRTC::RTCRtpSender)
    end
  end

  describe '#receiver' do
    it 'returns an RTCRtpReceiver' do
      transceiver = described_class.new
      expect(transceiver.receiver).to be_a(WebRTC::RTCRtpReceiver)
    end
  end

  describe '#stop' do
    it 'stops the transceiver' do
      transceiver = described_class.new
      transceiver.stop
      expect(transceiver.stopped?).to be true
      expect(transceiver.direction).to eq(:stopped)
    end
  end
end

RSpec.describe WebRTC::RTCRtpSender do
  describe '.get_capabilities' do
    it 'returns audio capabilities' do
      caps = described_class.get_capabilities(:audio)
      expect(caps[:codecs]).not_to be_empty
      expect(caps[:codecs].first[:mime_type]).to include('audio')
    end

    it 'returns video capabilities' do
      caps = described_class.get_capabilities(:video)
      expect(caps[:codecs]).not_to be_empty
      expect(caps[:codecs].first[:mime_type]).to include('video')
    end
  end

  describe '#get_parameters' do
    it 'returns parameters' do
      sender = described_class.new
      params = sender.get_parameters
      expect(params).to have_key(:encodings)
      expect(params).to have_key(:codecs)
    end
  end

  describe '#replace_track' do
    it 'replaces the track' do
      sender = described_class.new(track: WebRTC::MediaStreamTrack.new(kind: :audio))
      new_track = WebRTC::MediaStreamTrack.new(kind: :audio)
      sender.replace_track(new_track).await
      expect(sender.track).to eq(new_track)
    end
  end
end

RSpec.describe WebRTC::RTCRtpReceiver do
  describe '.get_capabilities' do
    it 'returns capabilities' do
      caps = described_class.get_capabilities(:audio)
      expect(caps[:codecs]).not_to be_empty
    end
  end

  describe '#get_parameters' do
    it 'returns parameters' do
      receiver = described_class.new
      params = receiver.get_parameters
      expect(params).to have_key(:codecs)
    end
  end
end
