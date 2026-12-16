# frozen_string_literal: true

require 'cgi'
require 'uri'

module ThirdPartyEmbeds
  IFRAME_PATTERN = /<iframe\b[^>]*>.*?<\/iframe>/im
  SOURCE_PATTERN = /\s+src=(['"])((?:https?:)?\/\/[^'"]+)\1/i

  PROVIDERS = {
    'youtube.com' => 'YouTube',
    'youtu.be' => 'YouTube',
    'slideshare.net' => 'SlideShare',
    'vimeo.com' => 'Vimeo',
    'livestream.com' => 'Livestream',
    'openntf.org' => 'OpenNTF'
  }.freeze

  module_function

  def protect(html)
    html.gsub(IFRAME_PATTERN) do |iframe|
      source = iframe.match(SOURCE_PATTERN)
      next iframe unless source

      url = normalize_url(source[2])
      provider = provider_name(url)
      protected_iframe = iframe.sub(SOURCE_PATTERN, %( data-third-party-src="#{CGI.escapeHTML(url)}"))
      protected_iframe = protected_iframe.sub(/\A<iframe\b/i, '<iframe hidden loading="lazy" data-third-party-frame')

      <<~HTML.chomp
        <div class="third-party-embed" data-third-party-provider="#{CGI.escapeHTML(provider)}">
          <div class="third-party-placeholder">
            <strong>External content from #{CGI.escapeHTML(provider)}</strong>
            <span>Loading this content transfers data to #{CGI.escapeHTML(provider)}.</span>
            <button type="button" data-third-party-load>Load content</button>
            <a href="/privacy-policy/#embedded-content">Privacy information</a>
          </div>
          #{protected_iframe}
        </div>
      HTML
    end
  end

  def normalize_url(url)
    return "https:#{url}" if url.start_with?('//')

    url.sub(/\Ahttp:/i, 'https:')
  end

  def provider_name(url)
    host = URI.parse(url).host.to_s.downcase.sub(/\Awww\./, '').sub(/\Ade\./, '')
    match = PROVIDERS.find { |domain, _name| host == domain || host.end_with?(".#{domain}") }
    match ? match[1] : host
  rescue URI::InvalidURIError
    'Drittanbieter'
  end
end

Jekyll::Hooks.register %i[documents pages], :post_render do |document|
  next unless document.output_ext == '.html' && document.output.include?('<iframe')

  document.output = ThirdPartyEmbeds.protect(document.output)
end
