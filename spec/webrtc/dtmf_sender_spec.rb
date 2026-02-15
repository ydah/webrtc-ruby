# frozen_string_literal: true

RSpec.describe WebRTC::RTCDTMFSender do
  let(:audio_track) { WebRTC::MediaStreamTrack.new(kind: :audio) }
  let(:video_track) { WebRTC::MediaStreamTrack.new(kind: :video) }
  let(:audio_sender) { WebRTC::RTCRtpSender.new(track: audio_track) }
  let(:video_sender) { WebRTC::RTCRtpSender.new(track: video_track) }

  describe '#can_insert_dtmf?' do
    it 'returns true for audio sender' do
      dtmf = described_class.new(sender: audio_sender)
      expect(dtmf.can_insert_dtmf?).to be true
    end

    it 'returns false for video sender' do
      dtmf = described_class.new(sender: video_sender)
      expect(dtmf.can_insert_dtmf?).to be false
    end

    it 'returns false for nil sender' do
      dtmf = described_class.new
      expect(dtmf.can_insert_dtmf?).to be false
    end
  end

  describe '#insert_dtmf' do
    it 'inserts valid tones' do
      dtmf = described_class.new(sender: audio_sender)
      expect { dtmf.insert_dtmf('123') }.not_to raise_error
    end

    it 'accepts all valid DTMF tones' do
      dtmf = described_class.new(sender: audio_sender)
      expect { dtmf.insert_dtmf('0123456789ABCD*#,') }.not_to raise_error
    end

    it 'raises error for invalid tones' do
      dtmf = described_class.new(sender: audio_sender)
      expect { dtmf.insert_dtmf('XYZ') }.to raise_error(WebRTC::InvalidParameterError)
    end

    it 'raises error when cannot insert' do
      dtmf = described_class.new(sender: video_sender)
      expect { dtmf.insert_dtmf('123') }.to raise_error(WebRTC::InvalidStateError)
    end

    it 'accepts duration parameter' do
      dtmf = described_class.new(sender: audio_sender)
      dtmf.insert_dtmf('1', duration: 200)
      expect(dtmf.duration).to eq(200)
    end

    it 'raises error for invalid duration' do
      dtmf = described_class.new(sender: audio_sender)
      expect { dtmf.insert_dtmf('1', duration: 10) }.to raise_error(WebRTC::InvalidParameterError)
    end

    it 'accepts inter_tone_gap parameter' do
      dtmf = described_class.new(sender: audio_sender)
      dtmf.insert_dtmf('1', inter_tone_gap: 100)
      expect(dtmf.inter_tone_gap).to eq(100)
    end
  end

  describe '#tone_buffer' do
    it 'starts empty' do
      dtmf = described_class.new(sender: audio_sender)
      expect(dtmf.tone_buffer).to eq('')
    end
  end

  describe '#on_tone_change' do
    it 'calls callback when tone is played' do
      dtmf = described_class.new(sender: audio_sender)
      tones = []
      dtmf.on_tone_change { |event| tones << event.tone }
      dtmf.insert_dtmf('1')

      expect(tones).to include('1')
    end
  end
end

RSpec.describe WebRTC::RTCDTMFToneChangeEvent do
  describe '#tone' do
    it 'returns the tone' do
      event = described_class.new(tone: '5')
      expect(event.tone).to eq('5')
    end
  end
end
