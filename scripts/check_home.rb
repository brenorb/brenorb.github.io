# frozen_string_literal: true

dir = ARGV.fetch(0, '_site')
main = File.read(File.join(dir, 'index.html'))[/<main\b.*?<\/main>/m] or abort 'Missing homepage'
%w[projects articles media].each do |kind|
  links = main.scan(%r{href="/(#{kind}/[^"/]+/)"}).flatten
  expected = kind == 'projects' ? 1 : 3
  abort "Wrong number of #{kind} links" unless links.uniq.size == expected
  links.each do |url|
    abort "Missing #{url}" unless File.file?(File.join(dir, url, 'index.html'))
  end
  abort "Missing #{kind} archive" unless main.include?(%Q(href="/#{kind}/"))
end
puts 'Verified featured project, recent articles, media and archives.'
