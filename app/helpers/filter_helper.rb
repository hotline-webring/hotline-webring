module FilterHelper
  def merge_params(new_params)
    uri = URI.parse(request.url)
    uri.query = Rack::Utils.build_query(request.query_parameters.merge(new_params.stringify_keys))
    uri.to_s
  end
end
