# Article audio pilot

Use the existing Jekyll bundle. These commands print to stdout and never upload.
Start with an original article in each language. The queue also lists media and
projects for review. Skip guest material, syndicated pieces, slides, quotations
without clearance and recordings already embedded in a post.

    bundle exec ruby scripts/narrations.rb queue
    bundle exec ruby scripts/narrations.rb script /articles/dez-anos-de-bitcoin/
    bundle exec ruby scripts/test_narrations.rb
    bundle exec ruby scripts/narrations.rb feed

Review the script against the page. Supply spoken equivalents for math, code,
images and abbreviations. The extraction deliberately omits players, tables
and code. Record a reading or use a stock TTS voice in the article language.
Listen through, correct pronunciation, disclose synthesis, export MP3 and
measure the final byte count. Keep scripts and previews outside the repository.

Only after approval and hosting, replace the empty map in _data/narrations.yml.
The following example uses fictional data.

    /articles/dez-anos-de-bitcoin/:
      audio_url: https://example.org/dez.mp3
      bytes: 1234567
      credit: Voz sintética em português

The post gets a player after the text so it cannot displace an existing
chapter target. Add optional HTTPS episode links under spotify and youtube.
Check the built page, the RSS enclosure, its byte count and the public URL.
Use the queue on each release to discover new posts. Keep voice generation
and publication manual until pronunciation and rights review are repeatable.

The feed is a local RSS preview, separate from the public Atom feed. Before
distribution, select hosting, add approved show artwork, channel metadata
and episode release dates, validate the feed and review account settings.
For Spotify, test one approved episode first. For YouTube, prepare a captioned
video with an owned cover and review it privately before adding to a playlist.
This pilot neither connects accounts nor publishes a public feed.
