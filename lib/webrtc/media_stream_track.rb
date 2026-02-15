# frozen_string_literal: true

module WebRTC
  class MediaStreamTrack
    KINDS = %i[audio video].freeze
    READY_STATES = %i[live ended].freeze

    attr_reader :id, :kind, :label, :ready_state
    attr_accessor :enabled, :muted, :content_hint

    def initialize(options = {})
      @id = options[:id] || generate_id
      @kind = options[:kind]&.to_sym
      @label = options[:label] || ''
      @enabled = options.fetch(:enabled, true)
      @muted = options.fetch(:muted, false)
      @ready_state = :live
      @content_hint = options[:content_hint] || ''
      @callbacks = {}
      @ptr = options[:ptr]

      validate!
    end

    def stop
      @ready_state = :ended
      @callbacks[:ended]&.call
    end

    def clone
      MediaStreamTrack.new(
        kind: kind,
        label: label,
        enabled: enabled,
        muted: muted,
        content_hint: content_hint
      )
    end

    def get_constraints
      {}
    end

    def get_capabilities
      {}
    end

    def get_settings
      {
        device_id: '',
        group_id: ''
      }
    end

    def apply_constraints(_constraints = {})
      Promise.resolve(nil)
    end

    def on_ended(&block)
      @callbacks[:ended] = block
    end

    def on_mute(&block)
      @callbacks[:mute] = block
    end

    def on_unmute(&block)
      @callbacks[:unmute] = block
    end

    private

    def generate_id
      "track-#{SecureRandom.uuid}"
    end

    def validate!
      return if kind.nil? || KINDS.include?(kind)

      raise InvalidParameterError, "Invalid track kind: #{kind}"
    end
  end
end
