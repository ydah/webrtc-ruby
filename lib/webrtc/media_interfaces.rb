# frozen_string_literal: true

module WebRTC
  class MediaStreamInterface
    attr_reader :stream

    def initialize(stream = MediaStream.new)
      @stream = stream
    end

    def add_track(track)
      @stream.add_track(track)
    end

    def remove_track(track)
      @stream.remove_track(track)
    end

    def get_tracks
      @stream.get_tracks
    end
  end

  class AudioTrackSinkInterface
    def on_data(_frame); end
  end

  class AudioTrackSourceInterface
    def initialize
      @sinks = []
    end

    def add_sink(sink)
      @sinks << sink unless @sinks.include?(sink)
    end

    def remove_sink(sink)
      @sinks.delete(sink)
    end

    def push_data(frame)
      @sinks.each { |sink| sink.on_data(frame) if sink.respond_to?(:on_data) }
    end
  end

  class AudioTrackInterface < MediaStreamTrack
    attr_reader :source

    def initialize(source: AudioTrackSourceInterface.new, **options)
      super({ kind: :audio }.merge(options))
      @source = source
    end

    def add_sink(sink)
      @source.add_sink(sink)
    end

    def remove_sink(sink)
      @source.remove_sink(sink)
    end
  end

  class VideoTrackSinkInterface
    def on_frame(_frame); end
  end

  class VideoTrackSourceInterface
    def initialize
      @sinks = []
    end

    def add_sink(sink)
      @sinks << sink unless @sinks.include?(sink)
    end

    def remove_sink(sink)
      @sinks.delete(sink)
    end

    def push_frame(frame)
      @sinks.each { |sink| sink.on_frame(frame) if sink.respond_to?(:on_frame) }
    end
  end

  class VideoTrackInterface < MediaStreamTrack
    attr_reader :source

    def initialize(source: VideoTrackSourceInterface.new, **options)
      super({ kind: :video }.merge(options))
      @source = source
    end

    def add_sink(sink)
      @source.add_sink(sink)
    end

    def remove_sink(sink)
      @source.remove_sink(sink)
    end
  end
end
