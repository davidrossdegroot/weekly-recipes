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
          notes: 'Makes great leftovers',
          instructions: [
            'Cut beef into 1-inch cubes, season with salt and pepper',
            'Brown beef in large pot with oil over medium-high heat (5-7 min)',
            'Add diced onion, carrots, celery and cook 5 minutes',
            'Add cubed potatoes, 4 cups beef broth, bay leaf',
            'Bring to boil, reduce to simmer, cover and cook 2-3 hours',
            'Stir occasionally, add water if needed',
            'Season with salt, pepper, herbs to taste',
            'Serve hot with crusty bread on the side'
          ]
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
          notes: 'Perfect for meal prep',
          instructions: [
            'Place whole chicken in large pot, cover with water, add salt',
            'Bring to boil, reduce heat and simmer 1 hour',
            'Remove chicken, let cool, shred meat off bones',
            'Strain broth or use 8 cups chicken broth',
            'Dice carrots, celery, onion and sauté in pot 5 minutes',
            'Add broth, bring to boil, add egg noodles',
            'Cook noodles 8-10 minutes until tender',
            'Add shredded chicken back in, season to taste',
            'For grilled cheese: butter bread, add cheese, grill both sides until golden'
          ]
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
          notes: 'Fun family activity',
          instructions: [
            'Remove pizza dough from fridge 30 minutes before using',
            'Preheat oven to 475°F with pizza stone/baking sheet inside',
            'Roll out dough on floured surface to desired thickness',
            'Transfer to parchment paper',
            'Spread thin layer of sauce, leaving 1-inch border',
            'Add shredded mozzarella, pepperoni, vegetables',
            'Slide pizza (on parchment) onto hot stone/sheet',
            'Bake 12-15 minutes until crust is golden and cheese bubbles',
            'Let cool 5 minutes, slice and serve with Caesar salad'
          ]
        }
      ],
      quick: [
        {
          name: 'TJ\'s frozen orange chicken + rice + vegetables',
          ingredients: {
            frozen: ['orange chicken', 'broccoli or snap peas'],
            pantry: ['rice']
          },
          notes: 'Kid-friendly, 20 minutes',
          instructions: [
            'Start rice: 1 cup rice + 2 cups water, bring to boil, simmer 15-18 min',
            'Heat orange chicken per package (usually microwave 4-5 min or oven 375°F for 20 min)',
            'Steam frozen vegetables: microwave with 2 tbsp water, covered, 3-4 minutes',
            'Or sauté vegetables in pan with a bit of oil until tender',
            'Serve orange chicken over rice with vegetables on the side'
          ]
        },
        {
          name: 'TJ\'s frozen lasagna + salad',
          ingredients: {
            frozen: ['lasagna'],
            produce: ['salad greens'],
            pantry: ['salad dressing']
          },
          notes: 'Easy backup meal',
          instructions: [
            'Preheat oven to 375°F (check package instructions)',
            'Remove lasagna from plastic packaging, keep in tray',
            'Cover with foil and bake 60-75 minutes',
            'Remove foil last 10 minutes to brown top',
            'Check center is hot (165°F)',
            'Let rest 5-10 minutes before cutting',
            'Meanwhile, prepare simple salad with greens and dressing'
          ]
        },
        {
          name: 'Pasta with TJ\'s sauce + salad',
          ingredients: {
            pantry: ['fresh pasta', 'marinara sauce'],
            frozen: ['meatballs'],
            produce: ['salad greens']
          },
          notes: 'Quick and satisfying',
          instructions: [
            'Bring large pot of salted water to boil',
            'Heat marinara sauce in separate pan over medium heat',
            'Cook frozen meatballs per package (microwave or add to sauce)',
            'Add fresh pasta to boiling water, cook 2-3 minutes until al dente',
            'Drain pasta, toss with sauce and meatballs',
            'Serve with simple green salad on the side'
          ]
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
          notes: 'Great leftovers for lunches',
          instructions: [
            'Brown ground turkey in large pot over medium heat, breaking it up (8-10 min)',
            'Add diced onion, cook until softened (5 min)',
            'Add diced tomatoes (2 cans), drained beans (2 cans), 1 cup water',
            'Season with chili powder, cumin, garlic powder, salt to taste',
            'Bring to boil, reduce heat and simmer 30 minutes, stirring occasionally',
            'Meanwhile, prepare cornbread per package instructions',
            'Usually: mix cornbread mix with egg and milk, pour in greased pan',
            'Bake at 400°F for 15-20 minutes until golden',
            'Serve chili hot with cornbread on the side'
          ]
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
      content += "**Dinner:** #{info[:meal][:name]}\n\n"

      # List ingredients by category
      content += "**Ingredients:**\n"
      info[:meal][:ingredients].each do |category, ingredients|
        ingredients.each { |ingredient| content += "- #{ingredient}\n" }
      end

      # Add cooking instructions
      if info[:meal][:instructions]
        content += "\n**Instructions:**\n"
        info[:meal][:instructions].each_with_index do |step, index|
          content += "#{index + 1}. #{step}\n"
        end
      end

      content += "\n*#{info[:meal][:notes]}*\n" if info[:meal][:notes]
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