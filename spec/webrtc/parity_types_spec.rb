# frozen_string_literal: true

RSpec.describe WebRTC::CreateOfferOptions do
  it 'serializes to hash' do
    options = described_class.new(ice_restart: true, voice_activity_detection: false)
    hash = options.to_h

    expect(hash[:ice_restart]).to be true
    expect(hash[:voice_activity_detection]).to be false
  end
end

RSpec.describe WebRTC::DataChannelInit do
  it 'serializes to hash' do
    init = described_class.new(ordered: false, max_retransmits: 3, protocol: 'json', negotiated: true, id: 1)
    hash = init.to_h

    expect(hash[:ordered]).to be false
    expect(hash[:max_retransmits]).to eq(3)
    expect(hash[:protocol]).to eq('json')
    expect(hash[:negotiated]).to be true
    expect(hash[:id]).to eq(1)
  end
end

RSpec.describe WebRTC::RTCError do
  it 'serializes error detail' do
    error = described_class.new(
      message: 'invalid sdp',
      error_type: WebRTC::RTCErrorType::INVALID_PARAMETER,
      error_detail: WebRTC::RTCErrorDetailType::SDP_SYNTAX_ERROR,
      sdp_line_number: 12,
      status_code: 400
    )
    hash = error.to_h

    expect(hash[:message]).to eq('invalid sdp')
    expect(hash[:errorType]).to eq(:invalid_parameter)
    expect(hash[:errorDetail]).to eq(:sdp_syntax_error)
    expect(hash[:sdpLineNumber]).to eq(12)
    expect(hash[:statusCode]).to eq(400)
  end
end

RSpec.describe WebRTC::RTCStatsResponse do
  it 'iterates over wrapped report' do
    report = WebRTC::RTCStatsReport.new('a' => 1, 'b' => 2)
    response = described_class.new(report)

    pairs = response.to_a
    expect(pairs).to include(['a', 1], ['b', 2])
  end
end
