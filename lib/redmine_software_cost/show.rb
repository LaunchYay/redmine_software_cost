# frozen_string_literal: true

module RedmineSoftwareCost
  # Everything that came over the web goes through content_tag or link_to, so it is shown as text.
  class Show
    def initialize(view, people)
      @view = view
      @people = people
    end

    def tools(names)
      names.size == 1 ? line(names.first) : table(names)
    end

    private

    def line(name)
      cost = Client.cost(name, @people)
      return @view.content_tag(:span, no(name, cost), class: 'software-cost') unless known?(cost)

      parts = [@view.content_tag(:strong, "#{cost['name']}: #{cost['costs']['says']}"), " (#{t(:software_cost_people, count: @people)}#{plan(cost)}) "]
      parts << source(cost)
      @view.content_tag(:span, @view.safe_join(parts), class: 'software-cost')
    end

    def table(names)
      head = @view.content_tag(:tr, @view.safe_join([
        t(:software_cost_tool), t(:software_cost_people, count: @people), t(:software_cost_plan), t(:software_cost_source)
      ].map { |h| @view.content_tag(:th, h) }))
      rows = names.map do |name|
        cost = Client.cost(name, @people)
        cells = if known?(cost)
                  [cost['name'], cost['costs']['says'], cost['costs']['plan'].to_s, source(cost)]
                else
                  [name, no(name, cost), '', '']
                end
        @view.content_tag(:tr, @view.safe_join(cells.map { |c| @view.content_tag(:td, c) }))
      end
      @view.content_tag(:table, @view.safe_join([head, *rows]), class: 'software-cost')
    end

    def known?(cost)
      cost['costs'].is_a?(Hash) && cost['costs']['says'].present?
    end

    def plan(cost)
      cost['costs']['plan'].present? ? ", #{cost['costs']['plan']}" : ''
    end

    # The maker's page with its day, and the page where the sum is worked out.
    def source(cost)
      seen = Array(cost['costs']['seen_at']).find { |s| s.is_a?(Hash) && web(s['page']) }
      parts = []
      if seen
        parts << @view.link_to(web(seen['page']).host, seen['page'], class: 'external')
        day = Date.iso8601(seen['seen'].to_s) rescue nil
        parts << " #{t(:software_cost_seen, day: @view.format_date(day))}" if day
      end
      page = cost['page'].to_s
      if page.start_with?("#{SITE}/")
        parts << ', ' if parts.any?
        parts << @view.link_to(t(:software_cost_worked_out), page, class: 'external')
      end
      @view.safe_join(parts)
    end

    def no(name, cost)
      reason = cost['error'].to_s
      # "Zoho" is the name of several tools; the answer names each with its short name in brackets.
      several = reason.scan(/\(([a-z0-9-]+), in [a-z0-9-]+\)/).flatten
      return t(:software_cost_several, name: name, tools: several.join(', ')) if several.any?
      return t(:software_cost_unknown, name: name) if reason.include?("don't have")

      t(:software_cost_no_answer, name: name)
    end

    def web(address)
      uri = URI.parse(address.to_s)
      uri if uri.is_a?(URI::HTTP) && uri.host
    rescue URI::InvalidURIError
      nil
    end

    def t(*args, **options)
      ::I18n.t(*args, **options)
    end
  end
end
