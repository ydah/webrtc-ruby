# frozen_string_literal: true

module WebRTC
  class BaseObserver
    def initialize(on_success: nil, on_failure: nil)
      @on_success = on_success
      @on_failure = on_failure
    end

    def on_success(value = nil)
      @on_success&.call(value)
    end

    def on_failure(error)
      @on_failure&.call(error)
    end
  end

  class CreateSessionDescriptionObserver < BaseObserver; end
  class SetSessionDescriptionObserver < BaseObserver; end
  class SetLocalDescriptionObserver < SetSessionDescriptionObserver; end
  class SetRemoteDescriptionObserver < SetSessionDescriptionObserver; end
  class AddIceCandidateObserver < BaseObserver; end

  class DataChannelObserver
    def initialize(on_open: nil, on_close: nil, on_message: nil, on_error: nil)
      @on_open = on_open
      @on_close = on_close
      @on_message = on_message
      @on_error = on_error
    end

    def bind(channel)
      channel.on_open { @on_open&.call }
      channel.on_close { @on_close&.call }
      channel.on_message { |message| @on_message&.call(message) }
      channel.on_error { |error| @on_error&.call(error) }
      channel
    end
  end

  class RTCStatsCollectorCallback
    def initialize(&block)
      @block = block
    end

    def on_stats_delivered(response)
      @block&.call(response)
    end
  end
end
