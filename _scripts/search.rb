require 'net/http'
require 'json'
require_relative 'denylist'

APPS_DIR = File.join(__dir__, '..', '_apps')

# URL slug from an app name. Norwegian letters are transliterated
# (æ -> ae, ø -> o, å -> a); other non-word characters are dropped.
def slugify(name)
  name.to_s.downcase.strip
      .gsub('æ', 'ae').gsub('ø', 'o').gsub('å', 'a')
      .gsub(' ', '-').gsub(/[^\w-]/, '')
end

# app_id => slug for every stored app, so an app that is already listed keeps
# its slug (and URL) even if slugify() would now produce something else.
def existing_slugs
  @existing_slugs ||= Dir[File.join(APPS_DIR, '*.md')].each_with_object({}) do |file, map|
    id = File.read(file, encoding: 'UTF-8')[/^app_id:\s*(\d+)/, 1]
    map[id.to_i] = File.basename(file, '.md') if id
  end
end

def slug_for(app)
  id = app['trackId'].to_i
  return existing_slugs[id] if existing_slugs[id]

  slug = slugify(app['trackName'])
  slug = "app-#{id}" if slug.delete('-').empty?
  slug = "#{slug}-#{id}" if File.exist?(File.join(APPS_DIR, "#{slug}.md"))
  slug
end

# Writes _apps/<slug>.md for an app from the iTunes API. Returns the slug, or
# nil when the app is on the denylist.
def store_app(app)
  if (reason = denied?(app))
    puts "Skipping denied app (#{reason}): #{app['trackName']}"
    return nil
  end

  slug = slug_for(app)
  existing_slugs[app['trackId'].to_i] = slug
  puts "Storing _apps/#{slug}.md"
  File.write(File.join(APPS_DIR, "#{slug}.md"), "---
layout: apps
slug: #{slug}
title: #{app['trackName'].to_json}
store: apple
app_id: #{app['trackId']}
date: #{app['currentVersionReleaseDate']}
published: #{app['releaseDate']}
---
")
  slug
end

def itunes(path)
  response = Net::HTTP.get_response(URI("https://itunes.apple.com/#{path}"))
  unless response.is_a?(Net::HTTPSuccess)
    puts "Got error code: #{response.code}"
    return []
  end
  JSON.parse(response.body)['results']
end

# Looks up one app by its App Store id and stores it. Returns the slug or nil.
def lookup(id)
  app = itunes("lookup?country=no&id=#{id}").find { |r| r['trackId'].to_s == id.to_s }
  return store_app(app) if app

  puts "No app found for id #{id}"
  nil
end

# Free-text search; asks before storing each result unless force is '--y'.
def search(term, force)
  itunes("search?country=NO&term=#{URI.encode_www_form_component(term)}&entity=software").each do |app|
    if force != '--y'
      puts "Do you want to store #{app['trackName'].to_json}?"
      next puts('Ok, NOT storing file') unless gets.chomp == 'y'
    end
    store_app(app)
  end
end

if __FILE__ == $0
  term, force = ARGV
  ARGV.clear
  search(term, force)
end
