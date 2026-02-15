# frozen_string_literal: true

RSpec.describe WebRTC do
  it 'has a version number' do
    expect(WebRTC::VERSION).not_to be_nil
  end

  describe '.init' do
    it 'initializes WebRTC' do
      expect(WebRTC.init).to be true
    end
  end

  describe '.cleanup' do
    it 'cleans up WebRTC' do
      expect { WebRTC.cleanup }.not_to raise_error
    end
  end
end
