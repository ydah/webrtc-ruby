# frozen_string_literal: true

module WebRTC
  class RTCDataChannel
    READY_STATES = %i[connecting open closing closed].freeze
    BINARY_TYPES = %i[blob arraybuffer].freeze

    attr_reader :label, :ordered, :max_packet_life_time, :max_retransmits, :protocol, :negotiated, :id
    attr_accessor :buffered_amount_low_threshold, :binary_type

    def initialize(ptr, options = {})
      @ptr = ptr
      @callbacks = {}
      @internal_callbacks = Hash.new { |h, k| h[k] = [] }
      @native_callbacks_setup = {}
      @binary_type = :arraybuffer
      @buffered_amount_low_threshold = 0
      @messages_sent = 0
      @bytes_sent = 0
      @messages_received = 0
      @bytes_received = 0

      @label = options[:label] || FFI.webrtc_data_channel_get_label(ptr)
      @ordered = options.fetch(:ordered, true)
      @max_packet_life_time = options[:max_packet_life_time]
      @max_retransmits = options[:max_retransmits]
      @protocol = options[:protocol] || ''
      @negotiated = options.fetch(:negotiated, false)
      @id = options[:id]
    end

    def ready_state
      return :closed if @ptr.nil?

      state_index = FFI.webrtc_data_channel_get_ready_state(@ptr)
      READY_STATES[state_index] || :unknown
    end

    def buffered_amount
      return 0 if @ptr.nil?

      FFI.webrtc_data_channel_get_buffered_amount(@ptr)
    end

    def send(data)
      raise InvalidStateError, 'DataChannel is not open' unless ready_state == :open

      is_binary = data.is_a?(String) && data.encoding == Encoding::BINARY
      send_data(data, is_binary)
    end

    def send_text(data)
      raise InvalidStateError, 'DataChannel is not open' unless ready_state == :open

      send_data(data.to_s, false)
    end

    def send_binary(data)
      raise InvalidStateError, 'DataChannel is not open' unless ready_state == :open

      send_data(data, true)
    end

    def close
      return if @ptr.nil?

      FFI.webrtc_data_channel_close(@ptr)
    end

    def destroy
      return if @ptr.nil?

      FFI.webrtc_data_channel_destroy(@ptr)
      @ptr = nil
    end

    def on_open(&block)
      @callbacks[:open] = block
      setup_open_callback
    end

    def on_close(&block)
      @callbacks[:close] = block
      setup_close_callback
    end

    def on_error(&block)
      @callbacks[:error] = block
    end

    def on_message(&block)
      @callbacks[:message] = block
      setup_message_callback
    end

    def on_buffered_amount_low(&block)
      @callbacks[:buffered_amount_low] = block
    end

    def observe(observer)
      return self unless observer.respond_to?(:bind)

      observer.bind(self)
    end

    def add_internal_listener(event, &block)
      return self unless block

      @internal_callbacks[event] << block
      case event
      when :open
        setup_open_callback
      when :close
        setup_close_callback
      when :message
        setup_message_callback
      end
      self
    end

    def stats_snapshot
      {
        messages_sent: @messages_sent,
        bytes_sent: @bytes_sent,
        messages_received: @messages_received,
        bytes_received: @bytes_received,
        state: ready_state
      }
    end

    private

    def send_data(data, is_binary)
      data_str = data.to_s
      ptr = ::FFI::MemoryPointer.from_string(data_str)
      error = FFI::Error.new

      result = FFI.webrtc_data_channel_send(@ptr, ptr, data_str.bytesize, is_binary, error)
      raise OperationError, error[:message] if result != 0

      @messages_sent += 1
      @bytes_sent += data_str.bytesize
      emit_internal(:sent, data_str.bytesize, is_binary)

      data_str.bytesize
    end

    def setup_open_callback
      return if @native_callbacks_setup[:open] || @ptr.nil?

      callback = proc do |_user_data|
        emit_internal(:open)
        @callbacks[:open]&.call
      end
      @callbacks[:open_proc] = callback
      @native_callbacks_setup[:open] = true
      FFI.webrtc_data_channel_on_open(@ptr, callback, ::FFI::Pointer::NULL)
    end

    def setup_close_callback
      return if @native_callbacks_setup[:close] || @ptr.nil?

      callback = proc do |_user_data|
        emit_internal(:close)
        @callbacks[:close]&.call
      end
      @callbacks[:close_proc] = callback
      @native_callbacks_setup[:close] = true
      FFI.webrtc_data_channel_on_close(@ptr, callback, ::FFI::Pointer::NULL)
    end

    def setup_message_callback
      return if @native_callbacks_setup[:message] || @ptr.nil?

      callback = proc do |data_ptr, length, is_binary, _user_data|
        data = data_ptr.read_bytes(length)
        data = data.force_encoding(Encoding::UTF_8) unless is_binary

        message = DataChannelMessage.new(data, is_binary)
        @messages_received += 1
        @bytes_received += data.bytesize
        emit_internal(:message, message)
        @callbacks[:message]&.call(message)
      end
      @callbacks[:message_proc] = callback
      @native_callbacks_setup[:message] = true
      FFI.webrtc_data_channel_on_message(@ptr, callback, ::FFI::Pointer::NULL)
    end

    def emit_internal(event, *args)
      callbacks = @internal_callbacks[event]
      return if callbacks.nil? || callbacks.empty?

      callbacks.each { |callback| callback.call(*args) }
    end
  end

  class MessageEvent
    attr_reader :data, :origin, :last_event_id

    def initialize(data, is_binary)
      @data = data
      @is_binary = is_binary
      @origin = ''
      @last_event_id = ''
    end

    def binary?
      @is_binary
    end

    def text?
      !@is_binary
    end
  end
end
