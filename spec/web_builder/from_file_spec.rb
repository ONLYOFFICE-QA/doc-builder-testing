# frozen_string_literal: true

require 'spec_helper'

describe 'Web builder | /docbuilder/from-file' do
  let(:docx_script) { 'js/web_builder/from_file/create_docx.js' }

  before do
    skip('This test only for Web Builder') unless web_builder?
  end

  describe 'successful build' do
    it 'returns key, urls and end for script file' do
      response = builder.build_from_file_raw(docx_script)
      expect(response['key']).to start_with('bld_')
      expect(response['urls'].keys).to eq(['FromFile.docx'])
      expect(response['end']).to be(true)
    end

    it 'builds docx from script file' do
      docx = builder.parse(builder.build_file_from_file(docx_script))
      expect(docx.elements.first.nonempty_runs.first.text).to eq('Created by docbuilder from-file')
    end

    it 'builds xlsx from script file' do
      xlsx = builder.parse(builder.build_file_from_file('js/web_builder/from_file/create_xlsx.js'))
      expect(xlsx.worksheets.first.rows[0].cells[0].text).to eq('from-file')
    end

    it 'passes argument from token to script' do
      docx = builder.parse(builder.build_file_from_file('js/web_builder/from_file/create_docx_with_argument.js',
                                                        text: 'Argument from token'))
      expect(docx.elements.first.nonempty_runs.first.text).to eq('Argument from token')
    end

    it 'accepts params form field' do
      response = builder.build_from_file_raw(docx_script, params: '{"async":false}')
      expect(response['urls']).not_to be_empty
    end
  end

  describe 'errors' do
    it 'returns invalid token error without token' do
      expect(builder.build_from_file_raw(docx_script, token: nil)).to eq('error' => -8)
    end

    it 'returns invalid token error for token signed with wrong secret' do
      token = builder.from_file_token(key: 'wrong-secret')
      expect(builder.build_from_file_raw(docx_script, token: token)).to eq('error' => -8)
    end

    it 'returns invalid token error for token without operation claim' do
      token = JWT.encode({ payload: {} }, 'doc-linux')
      expect(builder.build_from_file_raw(docx_script, token: token)).to eq('error' => -8)
    end

    it 'returns unknown error without file' do
      expect(builder.build_from_file_raw(nil)).to eq('error' => -1)
    end

    it 'returns unknown error for unsupported form field' do
      expect(builder.build_from_file_raw(docx_script, async: 'false')).to eq('error' => -1)
    end
  end
end
