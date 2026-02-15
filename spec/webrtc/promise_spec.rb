# frozen_string_literal: true

RSpec.describe WebRTC::Promise do
  describe '#await' do
    it 'returns the resolved value' do
      promise = described_class.new { 42 }
      expect(promise.await).to eq(42)
    end

    it 'raises error on rejection' do
      promise = described_class.new { raise 'test error' }
      expect { promise.await }.to raise_error(RuntimeError, 'test error')
    end
  end

  describe '.resolve' do
    it 'creates a resolved promise' do
      promise = described_class.resolve('value')
      expect(promise.await).to eq('value')
    end
  end

  describe '.reject' do
    it 'creates a rejected promise' do
      promise = described_class.reject(StandardError.new('error'))
      expect { promise.await }.to raise_error(StandardError, 'error')
    end
  end

  describe '#then' do
    it 'chains promises' do
      result = described_class.new { 1 }
                              .then { |v| v + 1 }
                              .then { |v| v * 2 }
                              .await

      expect(result).to eq(4)
    end
  end

  describe '#catch' do
    it 'handles errors' do
      result = described_class.new { raise 'error' }
                              .catch { |_e| 'recovered' }
                              .await

      expect(result).to eq('recovered')
    end
  end

  describe '#fulfilled?' do
    it 'returns true when resolved' do
      promise = described_class.resolve(1)
      promise.await
      expect(promise.fulfilled?).to be true
    end
  end
end
