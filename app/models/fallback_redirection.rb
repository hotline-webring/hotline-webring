class FallbackRedirection
  def url
    ENV.fetch("APPLICATION_HOST")
  end

  def next_url
    ENV.fetch("APPLICATION_HOST")
  end

  def previous_url
    ENV.fetch("APPLICATION_HOST")
  end
end
