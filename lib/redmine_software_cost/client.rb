# frozen_string_literal: true

require 'net/http'
require 'json'

module RedmineSoftwareCost
  # Asks the public API of skiptherest.com, which needs no key.
  # It sends the name of the tool and the number of people, nothing else.
  class Client
    KEPT = 24.hours
    TRY_AGAIN = 10.minutes

    # The answer as a hash. A no comes back as { 'error' => reason }.
    def self.cost(tool, people)
      key = "redmine_software_cost/1/#{Digest::SHA256.hexdigest(tool.downcase)}/#{people}"
      kept = Rails.cache.read(key)
      return kept if kept

      answer = fetch(tool, people)
      Rails.cache.write(key, answer, expires_in: answer['error'] ? TRY_AGAIN : KEPT)
      answer
    end

    def self.fetch(tool, people)
      uri = URI("#{SITE}/api/cost")
      uri.query = URI.encode_www_form(tool: tool, people: people)
      got = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 3, read_timeout: 5) do |http|
        http.get(uri.request_uri, 'User-Agent' => 'redmine_software_cost/1.0.0', 'Accept' => 'application/json')
      end
      data = JSON.parse(got.body.to_s)
      data.is_a?(Hash) ? data : { 'error' => 'no answer' }
    rescue StandardError => e
      Rails.logger.info "redmine_software_cost: #{e.class}: #{e.message}"
      { 'error' => 'no answer' }
    end
  end
end
