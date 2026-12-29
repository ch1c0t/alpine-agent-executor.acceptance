class GitHubAPI
  def self.paginate(path, key: nil)
    page = 1
    result = []
    loop do
      separator = path.include?("?") ? "&" : "?"
      url = "#{path}#{separator}per_page=100&page=#{page}"
      response = request(:get, url)
      items = key ? response.fetch(key) : response
      result.concat(items)
      break if items.length < 100
      page += 1
    end
    result
  end
end
