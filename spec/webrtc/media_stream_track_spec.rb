# frozen_string_literal: true

RSpec.describe WebRTC::MediaStreamTrack do
  describe '#initialize' do
    it 'creates an audio track' do
      track = described_class.new(kind: :audio, label: 'microphone')
      expect(track.kind).to eq(:audio)
      expect(track.label).to eq('microphone')
    end

    it 'creates a video track' do
      track = described_class.new(kind: :video, label: 'camera')
      expect(track.kind).to eq(:video)
    end

    it 'generates a unique id' do
      track1 = described_class.new(kind: :audio)
      track2 = described_class.new(kind: :audio)
      expect(track1.id).not_to eq(track2.id)
    end

    it 'raises error for invalid kind' do
      expect do
        described_class.new(kind: :invalid)
      end.to raise_error(WebRTC::InvalidParameterError)
    end
  end

  describe '#enabled' do
    it 'defaults to true' do
      track = described_class.new(kind: :audio)
      expect(track.enabled).to be true
    end

    it 'can be set' do
      track = described_class.new(kind: :audio)
      track.enabled = false
      expect(track.enabled).to be false
    end
  end

  describe '#ready_state' do
    it 'returns :live initially' do
      track = described_class.new(kind: :audio)
      expect(track.ready_state).to eq(:live)
    end
  end

  describe '#stop' do
    it 'ends the track' do
      track = described_class.new(kind: :audio)
      track.stop
      expect(track.ready_state).to eq(:ended)
    end

    it 'calls on_ended callback' do
      track = described_class.new(kind: :audio)
      called = false
      track.on_ended { called = true }
      track.stop
      expect(called).to be true
    end
  end

  describe '#clone' do
    it 'creates a copy with new id' do
      track = described_class.new(kind: :video, label: 'camera')
      cloned = track.clone
      expect(cloned.kind).to eq(:video)
      expect(cloned.label).to eq('camera')
      expect(cloned.id).not_to eq(track.id)
    end
  end
end
