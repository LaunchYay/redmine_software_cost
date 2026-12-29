# frozen_string_literal: true

require File.expand_path('../../../../test/test_helper', __dir__)

class SoftwareCostMacroTest < Redmine::HelperTest
  include ApplicationHelper
  include ERB::Util

  CALENDLY = {
    'name' => 'Calendly', 'page' => 'https://skiptherest.com/tools/calendly?people=10',
    'costs' => { 'says' => '$120 a month', 'plan' => 'Standard',
                 'seen_at' => [{ 'page' => 'https://calendly.com/pricing', 'seen' => '2026-12-27' }] }
  }.freeze

  def setup
    super
    Rails.cache.clear
    User.current = nil
  end

  def answers(by_name)
    RedmineSoftwareCost::Client.stubs(:fetch).with { |tool, people| @asked = [tool, people] }.returns(*by_name)
  end

  def test_one_tool
    answers([CALENDLY])
    html = textilizable('{{software_cost(calendly, people=10)}}')
    assert_equal ['calendly', 10], @asked
    assert_include 'Calendly: $120 a month', html
    assert_include '10 people, Standard', html
    assert_include 'href="https://calendly.com/pricing"', html
    assert_include 'href="https://skiptherest.com/tools/calendly?people=10"', html
  end

  def test_counts_the_members_of_the_project
    @project = Project.generate!
    3.times { User.add_to_project(User.generate!, @project) }
    answers([CALENDLY])
    textilizable('{{software_cost(calendly)}}', project: @project)
    assert_equal ['calendly', 3], @asked
  end

  def test_several_tools_make_a_table
    answers([CALENDLY, { 'error' => "We don't have “nope”." }])
    html = textilizable('{{software_cost(calendly, nope, people=2)}}')
    assert_select_in html, 'table.software-cost tr', 3
    assert_include 'nope: not known at skiptherest.com', html
  end

  def test_a_name_of_several_tools
    answers([{ 'error' => 'is the name of more than one tool here: Zoho CRM (zoho-crm, in small-crm) and Zoho Books (zoho-books, in invoices-and-books).' }])
    assert_include 'use one of: zoho-crm, zoho-books', textilizable('{{software_cost(zoho, people=2)}}')
  end

  def test_what_comes_over_the_web_is_only_text
    answers([{ 'name' => '<script>x</script>', 'page' => 'javascript:alert(1)',
               'costs' => { 'says' => '<b>1</b>', 'seen_at' => [{ 'page' => 'javascript:alert(2)', 'seen' => 'never' }] } }])
    html = textilizable('{{software_cost(bad, people=2)}}')
    assert_not_include '<script', html
    assert_not_include '<b>1', html
    assert_not_include 'javascript:', html
  end

  def test_wrong_words
    RedmineSoftwareCost::Client.expects(:fetch).never
    ['{{software_cost}}', '{{software_cost(calendly, people=none)}}', '{{software_cost(a,b,c,d,e,f,g)}}'].each do |text|
      assert_include 'Error executing the', textilizable(text).gsub(/<[^>]+>/, '')
    end
  end

  def test_no_answer_is_said_and_asked_again_later
    Net::HTTP.stubs(:start).raises(Errno::ECONNREFUSED)
    assert_include 'gives no answer now', textilizable('{{software_cost(calendly, people=2)}}')
  end
end
