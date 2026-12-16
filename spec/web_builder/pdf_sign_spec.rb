# frozen_string_literal: true

require 'spec_helper'

describe 'Web builder | sign parameter' do
  let(:script) { 'js/pdf/sign/sign_document.js' }

  before do
    skip('This test only for Web Builder') unless web_builder?
    skip('pdfsig is not supported on Windows') if Gem.win_platform?
  end

  # @param path [String] pdf file to check
  # @return [String] pdfsig output
  def pdfsig(path)
    `pdfsig '#{path}' 2>&1`
  end

  # @param sign [Object] value of sign parameter in jwt payload
  # @return [nil]
  def request_sign(sign)
    builder.add_payload_params(sign: sign)
  end

  it 'signs pdf with reason and location from request' do
    request_sign(reason: 'Approved by QA', location: 'Riga')
    pdf = builder.build_file(script)
    raw = File.binread(pdf)
    expect(pdfsig(pdf)).to include('Signature is Valid.', 'Total document signed')
    expect(raw).to include('/Reason (Approved by QA)', '/Location (Riga)')
  end

  it 'signs pdf with sign: true' do
    request_sign(true)
    expect(pdfsig(builder.build_file(script))).to include('Signature is Valid.', 'Total document signed')
  end

  it 'signs pdf with sign: "true" string' do
    request_sign('true')
    expect(pdfsig(builder.build_file(script))).to include('Signature is Valid.')
  end

  it 'does not sign pdf without sign' do
    expect(pdfsig(builder.build_file(script))).to include('does not contain any signatures')
  end

  it 'does not sign pdf with sign: false' do
    request_sign(false)
    expect(pdfsig(builder.build_file(script))).to include('does not contain any signatures')
  end

  it 'ignores reason with a quote and keeps location' do
    request_sign(reason: 'Bad "quoted" reason', location: 'Riga')
    pdf = builder.build_file(script)
    raw = File.binread(pdf)
    expect(pdfsig(pdf)).to include('Signature is Valid.')
    expect(raw).not_to include('quoted')
    expect(raw).to include('/Location (Riga)')
  end

  it 'returns input error for non-pdf output' do
    request_sign(true)
    expect { builder.build('js/pdf/sign/sign_docx_output.js') }.to raise_error(WebDocBuilderError, 'Input error.')
  end

  it 'returns input error for two pdf outputs' do
    request_sign(true)
    expect { builder.build('js/pdf/sign/sign_two_pdf_outputs.js') }.to raise_error(WebDocBuilderError, 'Input error.')
  end
end
