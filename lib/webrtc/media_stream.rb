# frozen_string_literal: true

module WebRTC
  class MediaStream
    attr_reader :id, :active

    def initialize(tracks = [])
      @id = generate_id
      @tracks = {}
      @callbacks = {}

      tracks.each { |track| add_track(track) }
    end

    def active?
      @tracks.values.any? { |track| track.ready_state == :live }
    end

    def get_audio_tracks
      @tracks.values.select { |track| track.kind == :audio }
    end

    def get_video_tracks
      @tracks.values.select { |track| track.kind == :video }
    end

    def get_tracks
      @tracks.values
    end

    def get_track_by_id(id)
      @tracks[id]
    end

    def add_track(track)
      return if @tracks.key?(track.id)

      @tracks[track.id] = track
      @callbacks[:add_track]&.call(track)
    end

    def remove_track(track)
      removed = @tracks.delete(track.id)
      @callbacks[:remove_track]&.call(track) if removed
      removed
    end

    def clone
      cloned_tracks = @tracks.values.map(&:clone)
      MediaStream.new(cloned_tracks)
    end

    def on_add_track(&block)
      @callbacks[:add_track] = block
    end

    def on_remove_track(&block)
      @callbacks[:remove_track] = block
    end

    private

    def generate_id
      "stream-#{SecureRandom.uuid}"
    end
  end
end
