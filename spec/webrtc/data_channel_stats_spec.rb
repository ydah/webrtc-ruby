# frozen_string_literal: true

RSpec.describe WebRTC::RTCDataChannel do
  let(:ptr) { ::FFI::Pointer.new(1) }

  before do
    allow(WebRTC::FFI).to receive(:webrtc_data_channel_get_label).and_return('dc')
    allow(WebRTC::FFI).to receive(:webrtc_data_channel_get_ready_state).and_return(1) # :open
    allow(WebRTC::FFI).to receive(:webrtc_data_channel_send).and_return(0)
  end

  it 'tracks sent message/byte counters' do
    channel = described_class.new(ptr)

    channel.send_text('hello')
    channel.send_binary("\x00\x01".b)

    stats = channel.stats_snapshot
    expect(stats[:messages_sent]).to eq(2)
    expect(stats[:bytes_sent]).to eq(7)
  end

  it 'tracks received message/byte counters' do
    channel = described_class.new(ptr)
    captured_callback = nil
    allow(WebRTC::FFI).to receive(:webrtc_data_channel_on_message) do |_ptr, callback, _user_data|
      captured_callback = callback
    end

    channel.on_message { |_message| }
    data = ::FFI::MemoryPointer.from_string('hello')
    captured_callback.call(data, 5, false, nil)

    stats = channel.stats_snapshot
    expect(stats[:messages_received]).to eq(1)
    expect(stats[:bytes_received]).to eq(5)
  end

  it 'supports internal listeners alongside user callbacks' do
    channel = described_class.new(ptr)
    captured_callback = nil
    allow(WebRTC::FFI).to receive(:webrtc_data_channel_on_open) do |_ptr, callback, _user_data|
      captured_callback = callback
    end

    internal_called = false
    user_called = false

    channel.add_internal_listener(:open) { internal_called = true }
    channel.on_open { user_called = true }
    captured_callback.call(nil)

    expect(internal_called).to be true
    expect(user_called).to be true
  end
end
