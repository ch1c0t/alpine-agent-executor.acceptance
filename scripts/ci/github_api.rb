require "json"
require "net/http"
require "uri"

module GitHubAPI
  API_URL = ENV.fetch("GITHUB_API_URL", "https://api.github.com")

  def self.request(method, path, body = nil)
    uri = URI("#{API_URL}#{path}")
    klass = Net::HTTP.const_get(method.to_s.capitalize)
    request = klass.new(uri)
    request["Accept"] = "application/vnd.github+json"
    request["Authorization"] = "Bearer #{ENV.fetch("GH_TOKEN")}"
    request["User-Agent"] = "alpine-agent-executor-acceptance"
    request["X-GitHub-Api-Version"] = "2022-11-28"
    request["Content-Type"] = "application/json"
    request.body = JSON.generate(body) if body

    response = Net::HTTP.start(
      uri.host, uri.port, use_ssl: uri.scheme == "https"
    ) { |http| http.request(request) }

    unless response.is_a?(Net::HTTPSuccess)
      raise "GitHub API #{method} #{path}: " \
            "#{response.code} #{response.body}"
    end

    response.body.empty? ? nil : JSON.parse(response.body)
  end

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
