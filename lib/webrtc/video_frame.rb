# frozen_string_literal: true

module WebRTC
  class I420Buffer
    attr_reader :width, :height, :stride_y, :stride_u, :stride_v
    attr_accessor :data_y, :data_u, :data_v

    def initialize(width:, height:, data_y: nil, data_u: nil, data_v: nil, stride_y: nil, stride_u: nil, stride_v: nil)
      @width = width
      @height = height
      @stride_y = stride_y || width
      @stride_u = stride_u || (width / 2)
      @stride_v = stride_v || (width / 2)
      @data_y = data_y || "\x00".b * (@stride_y * @height)
      @data_u = data_u || "\x80".b * (@stride_u * (@height / 2))
      @data_v = data_v || "\x80".b * (@stride_v * (@height / 2))
    end
  end

  class VideoFrame
    attr_reader :buffer, :timestamp_us, :rotation

    def initialize(buffer:, timestamp_us: nil, rotation: 0)
      @buffer = buffer
      @timestamp_us = timestamp_us || (Time.now.to_f * 1_000_000).to_i
      @rotation = rotation
    end
  end
end
