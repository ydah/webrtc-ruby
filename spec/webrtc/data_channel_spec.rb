# frozen_string_literal: true

RSpec.describe WebRTC::RTCDataChannel do
  let(:pc) { WebRTC::RTCPeerConnection.new }
  let(:dc) { pc.create_data_channel('test') }

  after do
    dc&.destroy
    pc&.close
  end

  describe '#label' do
    it 'returns the channel label' do
      expect(dc.label).to eq('test')
    end
  end

  describe '#ready_state' do
    # With real WebRTC implementation, channels start as :connecting
    # and only become :open after peer connection is established
    it 'returns :connecting for new channel (before connection established)' do
      expect(dc.ready_state).to eq(:connecting)
    end

    it 'returns :closed after close' do
      dc.close
      expect(dc.ready_state).to eq(:closed)
    end
  end

  describe '#ordered' do
    it 'defaults to true' do
      expect(dc.ordered).to be true
    end

    it 'can be set to false' do
      channel = pc.create_data_channel('unordered', ordered: false)
      expect(channel.ordered).to be false
    ensure
      channel&.destroy
    end
  end

  describe '#send' do
    # In real WebRTC, sending only works when channel is open
    it 'raises error when channel is not yet open' do
      expect { dc.send('hello') }.to raise_error(WebRTC::InvalidStateError)
    end

    it 'raises error when channel is closed' do
      dc.close
      expect { dc.send('hello') }.to raise_error(WebRTC::InvalidStateError)
    end
  end

  describe '#send_text' do
    it 'raises error when channel is not open' do
      expect { dc.send_text('hello world') }.to raise_error(WebRTC::InvalidStateError)
    end
  end

  describe '#send_binary' do
    it 'raises error when channel is not open' do
      expect { dc.send_binary("\x00\x01\x02".b) }.to raise_error(WebRTC::InvalidStateError)
    end
  end

  describe '#buffered_amount' do
    it 'returns 0 initially' do
      expect(dc.buffered_amount).to eq(0)
    end
  end

  describe '#close' do
    it 'closes the channel' do
      dc.close
      expect(dc.ready_state).to eq(:closed)
    end
  end

  describe 'callbacks' do
    it 'registers on_open callback' do
      dc.on_open { puts 'opened' }
    end

    it 'registers on_close callback' do
      dc.on_close { puts 'closed' }
    end

    it 'registers on_message callback' do
      dc.on_message { |msg| puts msg.data }
    end

    it 'registers on_error callback' do
      dc.on_error { |err| puts err }
    end
  end
end

RSpec.describe WebRTC::MessageEvent do
  describe '#binary?' do
    it 'returns true for binary data' do
      event = described_class.new("\x00\x01".b, true)
      expect(event.binary?).to be true
      expect(event.text?).to be false
    end

    it 'returns false for text data' do
      event = described_class.new('hello', false)
      expect(event.binary?).to be false
      expect(event.text?).to be true
    end
  end

  describe '#data' do
    it 'returns the message data' do
      event = described_class.new('test data', false)
      expect(event.data).to eq('test data')
    end
  end
end
