require_relative "../github_api"
require_relative "label_definitions"
module ProofComment
  class Labels
    def self.apply(repository, number, state)
      selected = DEFINITIONS.dig(state, 0)
      ensure_labels(repository) if selected
      path = "/repos/#{repository}/issues/#{number}/labels"
      current = GitHubAPI.request(:get, path).map { |item| item["name"] }
      DEFINITIONS.each_value do |name, _color, _description|
        remove(path, name) if current.include?(name) && name != selected
      end
      add(path, selected) if selected && !current.include?(selected)
    end
    def self.ensure_labels(repository)
      path = "/repos/#{repository}/labels"
      known = GitHubAPI.paginate(path).map { |item| item["name"] }
      DEFINITIONS.each_value do |name, color, description|
        next if known.include?(name)
        GitHubAPI.request(:post, path, {
          name: name, color: color, description: description
        })
      end
    end
    def self.remove(path, name)
      escaped = URI::DEFAULT_PARSER.escape(name)
      GitHubAPI.request(:delete, "#{path}/#{escaped}")
    end
    def self.add(path, name)
      GitHubAPI.request(:post, path, { labels: [name] })
    end
  end
end
