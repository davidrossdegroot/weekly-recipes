#!/usr/bin/env ruby
# frozen_string_literal: true

# Weekly Menu Generator for GitHub Actions
# Generates menu plans and grocery lists based on schedule inputs

require 'yaml'
require 'json'
require 'net/http'
require 'uri'
require 'date'

class MenuGenerator
  def initialize
    @github_token = ENV['GITHUB_TOKEN']
    @github_repo = ENV['GITHUB_REPOSITORY']
    
    # Default meal database
    @meals = {
      extensive: [
        {
          name: 'Slow-cooked beef stew with crusty bread',
          ingredients: {
            meat: ['beef stew meat (2 lbs)'],
            produce: ['carrots', 'potatoes', 'celery', 'onion'],
            bread: ['sourdough bread'],
            pantry: ['beef broth']
          },
          notes: 'Makes great leftovers'
        },
        {
          name: 'Homemade chicken noodle soup + grilled cheese',
          ingredients: {
            meat: ['whole chicken'],
            pantry: ['egg noodles', 'chicken broth'],
            produce: ['carrots', 'celery', 'onion'],
            bread: ['sourdough bread'],
            dairy: ['cheddar cheese', 'butter']
          },
          notes: 'Perfect for meal prep'
        },
        {
          name: 'TJ\'s pizza dough with homemade toppings + Caesar salad',
          ingredients: {
            bread: ['fresh pizza dough'],
            dairy: ['mozzarella cheese'],
            meat: ['pepperoni'],
            produce: ['pizza vegetables'],
            prepared: ['Caesar salad kit']
          },
          notes: 'Fun family activity'
        }
      ],
      quick: [
        {
          name: 'TJ\'s frozen orange chicken + rice + vegetables',
          ingredients: {
            frozen: ['orange chicken', 'broccoli or snap peas'],
            pantry: ['rice']
          },
          notes: 'Kid-friendly, 20 minutes'
        },
        {
          name: 'TJ\'s frozen lasagna + salad',
          ingredients: {
            frozen: ['lasagna'],
            produce: ['salad greens'],
            pantry: ['salad dressing']
          },
          notes: 'Easy backup meal'
        },
        {
          name: 'Pasta with TJ\'s sauce + salad',
          ingredients: {
            pantry: ['fresh pasta', 'marinara sauce'],
            frozen: ['meatballs'],
            produce: ['salad greens']
          },
          notes: 'Quick and satisfying'
        }
      ],
      medium: [
        {
          name: 'Homemade chili + cornbread',
          ingredients: {
            meat: ['ground turkey (1 lb)'],
            pantry: ['beans', 'diced tomatoes', 'cornbread mix', 'mild chili spices'],
            produce: ['onion']
          },
          notes: 'Great leftovers for lunches'
        }
      ]
    }
    
    @store_sections = {
      meat: 'Meat & Seafood',
      dairy: 'Dairy & Eggs',
      bread: 'Bread & Bakery',
      frozen: 'Frozen Foods',
      pantry: 'Pantry & Dry Goods',
      produce: 'Fresh Produce',
      prepared: 'Prepared Foods & Salads'
    }
  end

  def get_schedule_from_issues
    return nil unless @github_token && @github_repo
    
    uri = URI("https://api.github.com/repos/#{@github_repo}/issues")
    uri.query = URI.encode_www_form(
      labels: 'weekly-schedule',
      state: 'open',
      sort: 'created',
      direction: 'desc'
    )
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    
    request = Net::HTTP::Get.new(uri)
    request['Authorization'] = "token #{@github_token}"
    request['Accept'] = 'application/vnd.github.v3+json'
    
    begin
      response = http.request(request)
      issues = JSON.parse(response.body)
      
      return nil if issues.empty?
      
      # Parse the latest schedule issue
      latest_issue = issues.first
      parse_schedule_issue(latest_issue['body'])
    rescue => e
      puts "Error fetching schedule: #{e}"
      nil
    end
  end

  def parse_schedule_issue(issue_body)
    # Default schedule
    schedule = {
      'extensive_days' => ['saturday', 'sunday', 'monday'],
      'quick_days' => ['tuesday', 'thursday', 'friday'],
      'medium_days' => ['wednesday'],
      'group_sizes' => { 'tuesday' => 3, 'other' => 5 },
      'special_notes' => ''
    }
    
    # Try to extract YAML block
    if issue_body.include?('```yaml')
      yaml_start = issue_body.index('```yaml') + 7
      yaml_end = issue_body.index('```', yaml_start)
      yaml_content = issue_body[yaml_start...yaml_end].strip
      
      begin
        parsed = YAML.safe_load(yaml_content)
        schedule.merge!(parsed) if parsed.is_a?(Hash)
      rescue
        # If YAML parsing fails, use defaults
      end
    end
    
    schedule
  end

  def generate_weekly_menu(start_date, schedule)
    days = %w[monday tuesday wednesday thursday friday saturday sunday]
    menu = {}
    
    extensive_days = schedule['extensive_days'] || ['saturday', 'sunday', 'monday']
    quick_days = schedule['quick_days'] || ['tuesday', 'thursday', 'friday']
    medium_days = schedule['medium_days'] || ['wednesday']
    
    days.each_with_index do |day, index|
      current_date = start_date + index
      
      meal = if extensive_days.include?(day)
               @meals[:extensive][menu.size % @meals[:extensive].size]
             elsif quick_days.include?(day)
               @meals[:quick][menu.size % @meals[:quick].size]
             else
               @meals[:medium][0]
             end
      
      group_size = schedule.dig('group_sizes', day) || 
                   schedule.dig('group_sizes', 'other') || 5
      
      category = if extensive_days.include?(day)
                   'extensive'
                 elsif quick_days.include?(day)
                   'quick'
                 else
                   'medium'
                 end
      
      menu[day] = {
        date: current_date.strftime('%B %d'),
        meal: meal,
        group_size: group_size,
        category: category
      }
    end
    
    menu
  end

  def generate_grocery_list(menu)
    grocery_list = @store_sections.values.each_with_object({}) { |section, hash| hash[section] = [] }
    grocery_list['Condiments & Seasonings'] = []
    grocery_list['Snacks & Extras'] = []
    
    # Collect all ingredients
    all_ingredients = {}
    
    menu.each do |day, day_info|
      meal = day_info[:meal]
      meal[:ingredients].each do |category, ingredients|
        section = @store_sections[category] || 'Pantry & Dry Goods'
        
        all_ingredients[section] ||= Set.new
        ingredients.each { |ingredient| all_ingredients[section].add(ingredient) }
      end
    end
    
    # Add standard items
    all_ingredients['Condiments & Seasonings'] ||= Set.new
    all_ingredients['Condiments & Seasonings'].merge([
      'salt, pepper, basic herbs',
      'soup base/broth'
    ])
    
    all_ingredients['Snacks & Extras'] ||= Set.new
    all_ingredients['Snacks & Extras'].merge([
      'lunch items for work/school',
      'household basics if needed'
    ])
    
    # Convert to sorted arrays
    all_ingredients.each do |section, ingredients|
      grocery_list[section] = ingredients.to_a.sort
    end
    
    grocery_list
  end

  def write_menu_file(menu, week_start)
    filename = "menus-#{week_start.strftime('%b-%d').downcase}.md"
    
    content = "# Weekly Menu Plan - #{week_start.strftime('%B %d')} Week\n\n"
    
    menu.each do |day, info|
      category_note = case info[:category]
                      when 'extensive'
                        ' (Extensive - Home in afternoon)'
                      when 'quick'
                        if day == 'tuesday'
                          ' (Just me + 2 kids, mild flavors)'
                        else
                          " (#{info[:group_size]} people, potentially busy)"
                        end
                      else
                        ' (Open cooking day)'
                      end
      
      content += "## #{day.capitalize}#{category_note}\n"
      content += "**Dinner:** #{info[:meal][:name]}\n"
      
      # List ingredients by category
      info[:meal][:ingredients].each do |category, ingredients|
        ingredients.each { |ingredient| content += "- #{ingredient}\n" }
      end
      
      content += "- #{info[:meal][:notes]}\n" if info[:meal][:notes]
      content += "\n"
    end
    
    content += <<~LUNCH
      ## Lunch Options Throughout Week:
      - Leftover stew, soup, chili
      - TJ's frozen burritos
      - Sandwiches with leftover meats
      - TJ's pre-made salads
    LUNCH
    
    File.write(filename, content)
    filename
  end

  def write_grocery_file(grocery_list, week_start)
    filename = "grocery-list-#{week_start.strftime('%b-%d').downcase}.md"
    
    content = "# Grocery List - #{week_start.strftime('%B %d')} Week\n"
    content += "*Organized by Trader Joe's store sections*\n\n"
    
    grocery_list.each do |section, items|
      next if items.empty?
      
      content += "## #{section}\n"
      items.each { |item| content += "- [ ] #{item}\n" }
      content += "\n"
    end
    
    File.write(filename, content)
    filename
  end
end

def main
  generator = MenuGenerator.new
  
  # Calculate next Monday as start of week
  today = Date.today
  days_until_monday = (1 - today.wday) % 7
  days_until_monday = 7 if days_until_monday.zero? && today.monday?
  
  week_start = today + days_until_monday
  
  # Get schedule (from issues or use defaults)
  schedule = generator.get_schedule_from_issues
  schedule ||= {
    'extensive_days' => ['saturday', 'sunday', 'monday'],
    'quick_days' => ['tuesday', 'thursday', 'friday'],
    'medium_days' => ['wednesday'],
    'group_sizes' => { 'tuesday' => 3, 'other' => 5 }
  }
  
  # Generate menu and grocery list
  menu = generator.generate_weekly_menu(week_start, schedule)
  grocery_list = generator.generate_grocery_list(menu)
  
  # Write files
  menu_file = generator.write_menu_file(menu, week_start)
  grocery_file = generator.write_grocery_file(grocery_list, week_start)
  
  puts "Generated #{menu_file} and #{grocery_file}"
end

main if __FILE__ == $0