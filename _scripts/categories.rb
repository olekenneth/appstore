# Groups the stored apps by App Store genre and writes
#   _data/categories.json  category slug => { name, genre, apps: [app slugs, most rated first] }
#   kategori/<slug>.md     one page per category that has apps (stale pages are removed)
#
# Run after update.rb:  ruby _scripts/categories.rb
require 'json'
require 'yaml'
require 'fileutils'

ROOT = File.join(__dir__, '..')
genres = YAML.safe_load(File.read(File.join(ROOT, '_data', 'genres.yml'), encoding: 'UTF-8'))

apps = Dir[File.join(ROOT, '_apps', '*.md')].sort.filter_map do |file|
  slug = File.basename(file, '.md')
  data_file = File.join(ROOT, '_data', 'apps', "#{slug}.json")
  next unless File.exist?(data_file)

  data = JSON.parse(File.read(data_file, encoding: 'UTF-8'))
  { slug: slug, id: data['trackId'], genre: data['primaryGenreName'], ratings: data['userRatingCount'].to_i }
end

# Some apps are stored twice under different slugs; list each app id once.
apps = apps.uniq { |a| a[:id] }

categories = {}
apps.group_by { |a| a[:genre] }.each do |genre, list|
  info = genres[genre]
  unless info
    warn "No category for genre #{genre.inspect} (#{list.length} apps); add it to _data/genres.yml"
    next
  end
  cat = categories[info['slug']] ||= { 'name' => info['name'], 'genres' => [], 'apps' => [] }
  cat['genres'] << genre
  cat['apps'].concat(list)
end

categories.each_value do |cat|
  cat['apps'] = cat['apps'].sort_by { |a| [-a[:ratings], a[:slug]] }.map { |a| a[:slug] }
end
categories = categories.sort_by { |_, c| c['name'] }.to_h

File.write(File.join(ROOT, '_data', 'categories.json'), JSON.pretty_generate(categories) + "\n")

dir = File.join(ROOT, 'kategori')
FileUtils.mkdir_p(dir)
Dir[File.join(dir, '*.md')].each do |file|
  File.delete(file) unless categories.key?(File.basename(file, '.md'))
end
categories.each do |slug, cat|
  File.write(File.join(dir, "#{slug}.md"), <<~PAGE)
    ---
    layout: category
    category: #{slug}
    title: #{"#{cat['name']} – populære apper".to_json}
    description: #{"De mest populære #{cat['name'].downcase}-appene i Norge for iPhone og iPad, med rating, pris og skjermbilder.".to_json}
    permalink: /kategori/#{slug}/
    ---
  PAGE
end

puts "#{categories.length} categories, #{apps.length} apps"
