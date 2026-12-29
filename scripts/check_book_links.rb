# frozen_string_literal: true

require 'json'

# BR links from brenorb/btc-graph, keyed by the site's project slug.
catalog = {
  'o-padrao-bitcoin' => ['The Bitcoin Standard', '4byFMZo'],
  'o-pequeno-livro-do-bitcoin' => ['The Little Bitcoin Book', '3NMybNF']
}
# Existing affiliate links for titles outside the catalog.
local = {
  'o-padrao-fiduciario' => '4tT59ei',
  'o-manifesto-descomunista' => '4uZL0nw',
  'os-tres-porquinhos-na-vila-do-valor' => '41Y8T2H'
}

if ARGV.first
  resources = Dir.glob(File.join(ARGV.first, 'content/nodes/*.json')).flat_map do |path|
    JSON.parse(File.read(path)).fetch('resources', [])
  end
  catalog.each_value do |title, code|
    books = resources.select { |r| r['type'] == 'book' && r['title'] == title }
    urls = books.map { |r| r.dig('regionalUrls', 'BR') }.uniq
    abort "Check BR links in btc-graph for #{title}: #{urls.inspect}" unless urls == ["https://amzn.to/#{code}"]
  end
end

expected = catalog.transform_values(&:last).merge(local)
Dir.glob('{_posts,projects,articles,media,about,_includes,_layouts}/**/*.{md,html,markdown}').each do |path|
  links = File.read(path).scan(%r{https?://(?:[\w-]+\.)*(?:amazon\.[a-z.]+|amzn\.to)/[^\s)<>"']*}i)
  slug = File.basename(path, '.*').sub(/\A\d{4}-\d{2}-\d{2}-/, '')
  code = expected.delete(slug) if path.start_with?('_posts/')
  wanted = code ? ["https://amzn.to/#{code}"] : []
  abort "Unexpected Amazon links in #{path}: #{links.inspect}, expected #{wanted.inspect}" unless links == wanted
end
abort "Missing book pages: #{expected.keys.join(', ')}" unless expected.empty?
puts 'Book links match the inventory.'
