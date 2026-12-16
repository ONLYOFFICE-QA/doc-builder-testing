# frozen_string_literal: true

# Methods for working with `/docbuilder/from-file` endpoint
module WebDocBuilderFromFileHelper
  # Send script as multipart file to `/docbuilder/from-file`
  # @param script_file [String] path to script file
  # @param token [String, nil] jwt token sent as `token` form field,
  #   by default it is generated with `operation: docbuilder` claim
  # @param form_fields [Hash] additional form fields (e.g. `params`)
  # @return [Hash] parsed json response from server
  def build_from_file_raw(script_file, token: from_file_token, **form_fields)
    request = Net::HTTP::Post.new('/docbuilder/from-file')
    form = []
    form << ['token', token] if token
    form_fields.each { |name, value| form << [name.to_s, value] }
    form << ['file', File.binread(script_file), { filename: 'script.docbuilder' }] if script_file
    request.set_form(form, 'multipart/form-data')
    JSON.parse(@http.request(request).body)
  end

  # Build file using `/docbuilder/from-file` and download result
  # @param script_file [String] path to script file
  # @param kwargs [Hash] build arguments passed to script via `argument` claim
  # @return [String] path to built file
  def build_file_from_file(script_file, **kwargs)
    temp_script_data = change_output_file(script_file)
    claims = kwargs.empty? ? {} : { argument: kwargs }
    response = build_from_file_raw(temp_script_data[:temp_script_file].path, token: from_file_token(**claims))
    check_response_body_for_errors(response)
    download_file(response['urls'].values.first, temp_script_data[:output_file])
    temp_script_data[:output_file]
  end

  # @param claims [Hash] additional claims
  # @param key [String] jwt secret
  # @return [String] jwt token for `/docbuilder/from-file`
  def from_file_token(key: @jwt_key, **claims)
    JWT.encode({ operation: 'docbuilder' }.merge(claims), key)
  end
end
