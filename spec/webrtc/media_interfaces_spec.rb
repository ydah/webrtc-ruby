# frozen_string_literal: true

RSpec.describe WebRTC::MediaStreamInterface do
  it 'delegates track operations to MediaStream' do
    interface = described_class.new
    track = WebRTC::MediaStreamTrack.new(kind: :audio)

    interface.add_track(track)
    expect(interface.get_tracks).to include(track)

    interface.remove_track(track)
    expect(interface.get_tracks).not_to include(track)
  end
end

RSpec.describe WebRTC::AudioTrackSourceInterface do
  it 'delivers pushed data to sinks' do
    source = described_class.new
    received = nil
    sink = Class.new(WebRTC::AudioTrackSinkInterface) do
      def initialize(callback)
        @callback = callback
      end

      def on_data(frame)
        @callback.call(frame)
      end
    end.new(->(frame) { received = frame })

    source.add_sink(sink)
    source.push_data('pcm')

    expect(received).to eq('pcm')
  end
end

RSpec.describe WebRTC::VideoTrackSourceInterface do
  it 'delivers pushed frames to sinks' do
    source = described_class.new
    received = nil
    sink = Class.new(WebRTC::VideoTrackSinkInterface) do
      def initialize(callback)
        @callback = callback
      end

      def on_frame(frame)
        @callback.call(frame)
      end
    end.new(->(frame) { received = frame })

    source.add_sink(sink)
    source.push_frame('frame')

    expect(received).to eq('frame')
  end
end
