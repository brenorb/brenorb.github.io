# frozen_string_literal: true

require_relative "narrations"

text = Narrations.script("Read [this](https://example.org).\n\n<iframe>ignore</iframe>\n\n{% include player %}")
abort text unless text == "Read this."
posts = [{ path: "/articles/test/", title: "A & B", date: Date.new(2026, 1, 3) }]
recording = { "audio_url" => "https://example.org/test.mp3", "bytes" => 123, "credit" => "Test" }
site = { "url" => "https://example.org", "title" => "Test", "description" => "Test feed" }
xml = Nokogiri::XML(Narrations.feed(posts, { posts.first[:path] => recording }, site)) { |cfg| cfg.strict }
abort unless xml.at_xpath("//item/title").text == "A & B"
abort unless xml.at_xpath("//enclosure")["length"] == "123"
abort if Narrations.feed(posts, {}, site).include?("<item>")
[{ "bytes" => 0 }, { "credit" => "" }, { "audio_url" => "file:///tmp/test" }].each do |bad|
  begin
    Narrations.feed(posts, { posts.first[:path] => recording.merge(bad) }, site)
    abort "Accepted #{bad}"
  rescue RuntimeError
    next
  end
end
puts "Narration checks passed."

require "liquid"
template = Liquid::Template.parse(File.read(File.join(__dir__, "../_includes/narration.html")))
page = { "url" => "/articles/test/", "lang" => "en" }
data = { "narrations" => {} }
render = -> { template.render!("page" => page, "site" => { "data" => data }) }
abort unless render.call.strip.empty?
data["narrations"][page["url"]] = recording.merge("credit" => "A & B", "spotify" => "https://example.org/listen")
html = Nokogiri::HTML.fragment(render.call)
abort unless html.at_css("audio[controls]")["src"] == recording["audio_url"]
abort unless html.at_css("section")["aria-label"] == "Narration"
abort unless html.css("a").map(&:text) == %w[MP3 Spotify]
puts "Player checks passed."
