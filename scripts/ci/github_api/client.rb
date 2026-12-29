require "json"
require "net/http"
require "uri"

class GitHubAPI
  API_URL = ENV.fetch("GITHUB_API_URL", "https://api.github.com")

  def self.request(method, path, body = nil)
    uri = URI("#{API_URL}#{path}")
    request = Net::HTTP.const_get(method.to_s.capitalize).new(uri)
    request["Accept"] = "application/vnd.github+json"
    request["Authorization"] = "Bearer #{ENV.fetch("GH_TOKEN")}"
    request["User-Agent"] = "alpine-agent-executor-acceptance"
    request["X-GitHub-Api-Version"] = "2022-11-28"
    request["Content-Type"] = "application/json"
    request.body = JSON.generate(body) if body
    response = Net::HTTP.start(uri.host, uri.port,
      use_ssl: uri.scheme == "https") { |http| http.request(request) }
    unless response.is_a?(Net::HTTPSuccess)
      detail = "#{response.code} #{response.body}"
      raise "GitHub API #{method} #{path}: #{detail}"
    end
    response.body.empty? ? nil : JSON.parse(response.body)
  end
end
