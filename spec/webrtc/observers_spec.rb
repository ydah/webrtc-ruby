# frozen_string_literal: true

RSpec.describe WebRTC::CreateSessionDescriptionObserver do
  describe '#on_success' do
    it 'calls the success callback' do
      called = false
      observer = described_class.new(on_success: ->(_desc) { called = true })

      observer.on_success(:ok)

      expect(called).to be true
    end
  end

  describe '#on_failure' do
    it 'calls the failure callback' do
      called = false
      observer = described_class.new(on_failure: ->(_error) { called = true })

      observer.on_failure(StandardError.new('error'))

      expect(called).to be true
    end
  end
end

RSpec.describe WebRTC::DataChannelObserver do
  it 'binds callbacks to the channel' do
    open = false
    close = false
    message = nil
    error = nil

    observer = described_class.new(
      on_open: -> { open = true },
      on_close: -> { close = true },
      on_message: ->(msg) { message = msg },
      on_error: ->(err) { error = err }
    )

    channel = Class.new do
      attr_reader :open_callback, :close_callback, :message_callback, :error_callback

      def on_open(&block)
        @open_callback = block
      end

      def on_close(&block)
        @close_callback = block
      end

      def on_message(&block)
        @message_callback = block
      end

      def on_error(&block)
        @error_callback = block
      end
    end.new
    observer.bind(channel)

    channel.open_callback.call
    channel.close_callback.call
    channel.message_callback.call('msg')
    channel.error_callback.call('err')

    expect(open).to be true
    expect(close).to be true
    expect(message).to eq('msg')
    expect(error).to eq('err')
  end
end

RSpec.describe WebRTC::RTCStatsCollectorCallback do
  it 'yields stats responses' do
    delivered = nil
    callback = described_class.new { |response| delivered = response }
    response = instance_double(WebRTC::RTCStatsResponse)

    callback.on_stats_delivered(response)

    expect(delivered).to eq(response)
  end
end
