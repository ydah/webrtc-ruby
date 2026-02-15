# frozen_string_literal: true

RSpec.describe WebRTC::MediaStream do
  let(:audio_track) { WebRTC::MediaStreamTrack.new(kind: :audio) }
  let(:video_track) { WebRTC::MediaStreamTrack.new(kind: :video) }

  describe '#initialize' do
    it 'creates an empty stream' do
      stream = described_class.new
      expect(stream.get_tracks).to be_empty
    end

    it 'creates a stream with tracks' do
      stream = described_class.new([audio_track, video_track])
      expect(stream.get_tracks.size).to eq(2)
    end
  end

  describe '#get_audio_tracks' do
    it 'returns only audio tracks' do
      stream = described_class.new([audio_track, video_track])
      expect(stream.get_audio_tracks.size).to eq(1)
      expect(stream.get_audio_tracks.first.kind).to eq(:audio)
    end
  end

  describe '#get_video_tracks' do
    it 'returns only video tracks' do
      stream = described_class.new([audio_track, video_track])
      expect(stream.get_video_tracks.size).to eq(1)
      expect(stream.get_video_tracks.first.kind).to eq(:video)
    end
  end

  describe '#add_track' do
    it 'adds a track to the stream' do
      stream = described_class.new
      stream.add_track(audio_track)
      expect(stream.get_tracks).to include(audio_track)
    end

    it 'does not add duplicate tracks' do
      stream = described_class.new([audio_track])
      stream.add_track(audio_track)
      expect(stream.get_tracks.size).to eq(1)
    end

    it 'calls on_add_track callback' do
      stream = described_class.new
      added = nil
      stream.on_add_track { |t| added = t }
      stream.add_track(audio_track)
      expect(added).to eq(audio_track)
    end
  end

  describe '#remove_track' do
    it 'removes a track from the stream' do
      stream = described_class.new([audio_track])
      stream.remove_track(audio_track)
      expect(stream.get_tracks).to be_empty
    end

    it 'calls on_remove_track callback' do
      stream = described_class.new([audio_track])
      removed = nil
      stream.on_remove_track { |t| removed = t }
      stream.remove_track(audio_track)
      expect(removed).to eq(audio_track)
    end
  end

  describe '#get_track_by_id' do
    it 'finds a track by id' do
      stream = described_class.new([audio_track])
      expect(stream.get_track_by_id(audio_track.id)).to eq(audio_track)
    end

    it 'returns nil for unknown id' do
      stream = described_class.new
      expect(stream.get_track_by_id('unknown')).to be_nil
    end
  end

  describe '#active?' do
    it 'returns true when tracks are live' do
      stream = described_class.new([audio_track])
      expect(stream.active?).to be true
    end

    it 'returns false when all tracks ended' do
      audio_track.stop
      stream = described_class.new([audio_track])
      expect(stream.active?).to be false
    end
  end

  describe '#clone' do
    it 'creates a copy with cloned tracks' do
      stream = described_class.new([audio_track])
      cloned = stream.clone
      expect(cloned.get_tracks.size).to eq(1)
      expect(cloned.id).not_to eq(stream.id)
    end
  end
end
