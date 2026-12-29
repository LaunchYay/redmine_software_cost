# frozen_string_literal: true

Redmine::Plugin.register :redmine_software_cost do
  name 'Software Cost'
  author 'Skip The Rest'
  author_url 'https://skiptherest.com'
  description "Wiki macro {{software_cost(calendly)}}: what an online tool costs for the people of this project, with the maker's page and the day the price was seen. Asks skiptherest.com."
  version '1.0.0'
  url 'https://github.com/LaunchYay/redmine_software_cost'
  requires_redmine version_or_higher: '5.0'
end

Redmine::WikiFormatting::Macros.register do
  desc "What online software costs for a number of people, with the page and the day of each price. Examples:\n\n" \
       "{{software_cost(calendly)}} -- for the members of this project\n" \
       "{{software_cost(calendly, people=12)}} -- for 12 people\n" \
       "{{software_cost(calendly, acuity-scheduling, booksy)}} -- a table of up to 6 tools"
  macro :software_cost do |_obj, args|
    args, options = extract_macro_options(args, :people)
    names = args.map { |a| a.to_s.strip }.reject(&:blank?).uniq
    raise 'name a tool, for example calendly' if names.empty?
    raise "name at most #{RedmineSoftwareCost::MOST} tools" if names.size > RedmineSoftwareCost::MOST

    people = options[:people].presence || (@project && @project.users.count)
    people = people.to_s
    people = '1' if people == '0' || people.empty?
    raise 'people is a whole number from 1 up' unless people.match?(/\A[1-9]\d{0,4}\z/)

    RedmineSoftwareCost::Show.new(self, people.to_i).tools(names)
  end
end
