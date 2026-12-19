require 'net/http'
require 'json'
require './_scripts/search.rb'

# Norwegian App Store top lists to ingest.
FEEDS = {
  'top-free' => 'https://rss.marketingtools.apple.com/api/v2/no/apps/top-free/100/apps.json',
  'top-paid' => 'https://rss.marketingtools.apple.com/api/v2/no/apps/top-paid/50/apps.json',
}

toplist = { 'updated' => Time.now.utc.strftime('%Y-%m-%d') }

FEEDS.each do |name, url|
  response = Net::HTTP.get_response(URI(url))
  unless response.is_a?(Net::HTTPSuccess)
    puts "#{name}: got error code #{response.code}"
    next
  end

  results = JSON.parse(response.body)['feed']['results']
  puts "#{name}: #{results.length} apps"
  toplist[name] = results.filter_map { |app| lookup(app['id']) }.uniq
end

# Read by the top-list page and the front page. Only written when both lists came back.
if FEEDS.keys.all? { |name| toplist[name]&.any? }
  File.write('_data/toplist.json', JSON.pretty_generate(toplist) + "\n")
end
