# frozen_string_literal: true

require 'json'
require 'yaml'
require 'date'

dir = ARGV.fetch(0, '_site')
counts = Hash.new(0)
Dir.glob('_posts/*.md').each do |path|
  post = YAML.load_file(path, permitted_classes: [Date, Time])
  next unless post['content_type'] == 'media' && post['published'] != false

  html = File.read(File.join(dir, post.fetch('permalink'), 'index.html'))
  objects = html.scan(%r{<script type="application/ld\+json">(.*?)</script>}m).flatten.map { |s| JSON.parse(s) }
  kind = post['category'] == 'podcast' ? 'PodcastEpisode' : 'CreativeWork'
  work = objects.find { |o| o['@type'] == kind } or abort "Missing #{kind} in #{path}"
  abort "Generic article in #{path}" if objects.any? { |o| o['@type'] == 'Article' }
  source = post['external_url'] || post['media_url']
  source = "https://www.youtube.com/watch?v=#{post['youtube_id']}" if post['youtube_id']
  header = html[/<div class="media-header">.*?<\/div>/m]
  abort "Missing media link in #{path}" unless source && header&.include?(%Q(href="#{source.gsub('&', '&amp;')}"))
  if post['youtube_id'] || post['media_url']
    type = post['media_type'] == 'audio' ? 'AudioObject' : 'VideoObject'
    id = work.dig('encoding', '@id')
    abort "Missing #{type} in #{path}" unless id && objects.any? { |o| o['@id'] == id && o['@type'] == type }
    counts[type] += 1
  end
  counts[kind] += 1
end
abort 'No media pages tested' if counts.empty?
puts counts.inspect
