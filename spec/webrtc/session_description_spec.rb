# frozen_string_literal: true

RSpec.describe WebRTC::RTCSessionDescription do
  describe '#initialize' do
    it 'creates a session description with type and sdp' do
      desc = described_class.new(type: :offer, sdp: 'v=0')
      expect(desc.type).to eq(:offer)
      expect(desc.sdp).to eq('v=0')
    end

    it 'accepts string type' do
      desc = described_class.new(type: 'answer', sdp: 'v=0')
      expect(desc.type).to eq(:answer)
    end

    it 'raises error for invalid type' do
      expect do
        described_class.new(type: :invalid, sdp: 'v=0')
      end.to raise_error(WebRTC::InvalidParameterError)
    end

    it 'allows nil type' do
      desc = described_class.new(sdp: 'v=0')
      expect(desc.type).to be_nil
    end
  end

  describe '#to_h' do
    it 'returns a hash representation' do
      desc = described_class.new(type: :offer, sdp: 'v=0')
      expect(desc.to_h).to eq({ type: :offer, sdp: 'v=0' })
    end
  end

  describe '#to_ptr' do
    it 'creates a native pointer' do
      desc = described_class.new(type: :offer, sdp: 'v=0')
      ptr = desc.to_ptr
      expect(ptr).not_to be_null
    ensure
      desc&.release
    end
  end
end
