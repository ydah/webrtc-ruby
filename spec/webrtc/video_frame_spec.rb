# frozen_string_literal: true

RSpec.describe WebRTC::I420Buffer do
  it 'initializes planar buffers with expected sizes' do
    buffer = described_class.new(width: 640, height: 480)

    expect(buffer.data_y.bytesize).to eq(640 * 480)
    expect(buffer.data_u.bytesize).to eq(320 * 240)
    expect(buffer.data_v.bytesize).to eq(320 * 240)
  end
end

RSpec.describe WebRTC::VideoFrame do
  it 'stores frame metadata' do
    buffer = WebRTC::I420Buffer.new(width: 16, height: 16)
    frame = described_class.new(buffer: buffer, timestamp_us: 1234, rotation: 90)

    expect(frame.buffer).to eq(buffer)
    expect(frame.timestamp_us).to eq(1234)
    expect(frame.rotation).to eq(90)
  end
end
