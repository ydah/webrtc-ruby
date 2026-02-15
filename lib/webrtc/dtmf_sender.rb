# frozen_string_literal: true

module WebRTC
  class RTCDTMFSender
    VALID_TONES = '0123456789ABCD*#,'

    attr_reader :tone_buffer, :duration, :inter_tone_gap

    def initialize(options = {})
      @sender = options[:sender]
      @tone_buffer = ''
      @duration = 100
      @inter_tone_gap = 70
      @callbacks = {}
    end

    def can_insert_dtmf?
      @sender&.track&.kind == :audio
    end

    def insert_dtmf(tones, duration: 100, inter_tone_gap: 70)
      raise InvalidStateError, 'Cannot insert DTMF' unless can_insert_dtmf?

      validate_tones!(tones)
      validate_duration!(duration)
      validate_inter_tone_gap!(inter_tone_gap)

      @duration = duration
      @inter_tone_gap = inter_tone_gap
      @tone_buffer = tones.upcase

      schedule_tone_playback
    end

    def on_tone_change(&block)
      @callbacks[:tone_change] = block
    end

    private

    def validate_tones!(tones)
      tones.each_char do |char|
        raise InvalidParameterError, "Invalid DTMF tone: #{char}" unless VALID_TONES.include?(char.upcase)
      end
    end

    def validate_duration!(duration)
      return if duration >= 40 && duration <= 6000

      raise InvalidParameterError, 'Duration must be between 40 and 6000 ms'
    end

    def validate_inter_tone_gap!(gap)
      return if gap >= 30

      raise InvalidParameterError, 'Inter-tone gap must be at least 30 ms'
    end

    def schedule_tone_playback
      return if @tone_buffer.empty?

      tone = @tone_buffer[0]
      @tone_buffer = @tone_buffer[1..]

      emit_tone_change(tone)
    end

    def emit_tone_change(tone)
      event = RTCDTMFToneChangeEvent.new(tone: tone)
      @callbacks[:tone_change]&.call(event)
    end
  end

  class RTCDTMFToneChangeEvent
    attr_reader :tone

    def initialize(tone:)
      @tone = tone
    end
  end
end
