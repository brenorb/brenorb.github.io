# frozen_string_literal: true

require "date"
require "json"
require "kramdown"
require "kramdown-parser-gfm"
require "nokogiri"
require "time"
require "uri"
require "yaml"

module Narrations
  module_function

  def script(body)
    markdown = body.gsub(/\{%.*?%\}|\{\{.*?\}\}|\{:[^}]*\}/m, "")
    doc = Nokogiri::HTML.fragment(Kramdown::Document.new(markdown, input: "GFM").to_html)
    doc.css("pre, code, iframe, script, style, audio, video, table, svg, .footnotes").remove
    doc.children.map { |n| n.text.gsub(/\s+/, " ").strip }.reject(&:empty?).join("\n\n")
  end

  def inventory(root, today = Date.today)
    Dir.glob(File.join(root, "_posts/*.md")).sort.reverse.filter_map do |path|
      _, front, body = File.read(path).split(/^---[ \t]*$/, 3)
      data = YAML.safe_load(front, permitted_classes: [Date, Time])
      next if data["published"] == false || data["sitemap"] == false || data["noindex"]
      date = Date.parse(data.fetch("date").to_s)
      next if date > today
      {
        path: data.fetch("permalink"), title: data.fetch("title"),
        lang: data.fetch("lang", "pt-BR"), date: date,
        kind: data.fetch("content_type", "article"), script: script(body)
      }
    end
  end

  def feed(posts, approved, site)
    by_path = posts.to_h { |post| [post[:path], post] }
    seen = {}
    approved.each do |path, recording|
      by_path.fetch(path)
      %w[audio_url spotify youtube].each do |key|
        next if key != "audio_url" && !recording.key?(key)
        url = URI.parse(recording.fetch(key))
        raise "Expected HTTPS for #{path}" unless url.is_a?(URI::HTTPS) && url.host && !url.userinfo
      end
      bytes = recording.fetch("bytes")
      raise "Invalid byte count" unless bytes.is_a?(Integer) && bytes.positive?
      raise "Missing narration credit" if recording.fetch("credit").to_s.strip.empty?
      raise "Duplicate audio" if seen[recording["audio_url"]]
      seen[recording["audio_url"]] = true
    end

    Nokogiri::XML::Builder.new(encoding: "UTF-8") do |xml|
      xml.rss(version: "2.0") do
        xml.channel do
          xml.title "#{site.fetch('title')} · Textos em áudio"
          xml.link site.fetch("url")
          xml.description site.fetch("description")
          posts.each do |post|
            recording = approved[post[:path]]
            next unless recording
            url = site["url"] + post[:path]
            xml.item do
              xml.title post[:title]
              xml.link url
              xml.guid "#{url}#narration", isPermaLink: "false"
              xml.description recording["credit"]
              xml.pubDate post[:date].to_time.utc.rfc2822
              xml.enclosure url: recording["audio_url"], length: recording["bytes"], type: "audio/mpeg"
            end
          end
        end
      end
    end.to_xml
  end
end

if $PROGRAM_NAME == __FILE__
  root = File.expand_path("..", __dir__)
  posts = Narrations.inventory(root)
  approved = YAML.safe_load_file(File.join(root, "_data/narrations.yml"))
  site = YAML.safe_load_file(File.join(root, "_config.yml"))
  preview = Narrations.feed(posts, approved, site)
  case ARGV.first
  when "feed" then puts preview
  when "script"
    post = posts.find { |p| p[:path] == ARGV[1] } or abort "Unknown post"
    puts post[:title], "", post[:script]
  when "queue"
    puts JSON.pretty_generate(posts.reject { |p| approved.key?(p[:path]) }.map { |p| p.except(:script) })
  else abort "Use queue, script /articles/slug/ or feed"
  end
end
