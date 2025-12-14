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
    
    # Default meal database with cuisine and store tags
    @meals = {
      extensive: [
        {
          name: 'Slow-cooked beef stew with crusty bread',
          cuisine: 'comfort',
          store: 'any',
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
          cuisine: 'comfort',
          store: 'any',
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
          name: 'Homemade pizza with toppings + Caesar salad',
          cuisine: 'italian',
          store: 'any',
          ingredients: {
            bread: ['fresh pizza dough or store-bought'],
            dairy: ['mozzarella cheese'],
            meat: ['pepperoni'],
            produce: ['pizza vegetables'],
            prepared: ['Caesar salad kit (or make fresh)'],
            pantry: ['pizza sauce']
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
        },
        {
          name: 'Chicken tikka masala with basmati rice + naan',
          cuisine: 'indian',
          store: 'any',
          ingredients: {
            meat: ['chicken breast (2 lbs)'],
            dairy: ['plain yogurt', 'heavy cream'],
            pantry: ['basmati rice', 'tikka masala spices', 'tomato paste', 'canned tomatoes'],
            produce: ['onion', 'garlic', 'ginger'],
            bread: ['naan bread']
          },
          notes: 'Can marinate chicken night before',
          instructions: [
            'Marinate chicken cubes in yogurt + spices (1 tsp each: cumin, coriander, garam masala, turmeric) for 30+ min',
            'Cook basmati rice: 1 cup rice + 2 cups water, simmer 15-18 min',
            'Sauté diced onion, minced garlic, ginger in oil until soft (7 min)',
            'Add tomato paste, canned tomatoes, tikka spices, simmer 10 min',
            'In separate pan, sear marinated chicken until cooked through',
            'Add chicken to sauce, stir in heavy cream, simmer 10 more min',
            'Warm naan in oven or skillet',
            'Serve chicken tikka masala over rice with naan on side'
          ]
        },
        {
          name: 'Slow-cooker carnitas tacos with all the fixings',
          cuisine: 'mexican',
          store: 'any',
          ingredients: {
            meat: ['pork shoulder (3 lbs)'],
            produce: ['onion', 'lime', 'cilantro', 'avocado', 'tomatoes'],
            pantry: ['taco seasoning', 'tortillas (corn or flour)'],
            dairy: ['sour cream', 'cotija or cheddar cheese']
          },
          notes: 'Set and forget in morning, perfect for busy dinner',
          instructions: [
            'Cut pork shoulder into large chunks, season with taco seasoning',
            'Place in slow cooker with sliced onion, 1 cup water or broth',
            'Cook on low 8 hours or high 4-5 hours until tender',
            'Shred pork with forks, broil in oven 5 min for crispy edges',
            'Prepare toppings: dice tomatoes, chop cilantro, slice avocado',
            'Warm tortillas in dry skillet',
            'Serve carnitas in tortillas with lime, cilantro, cheese, sour cream, avocado'
          ]
        },
        {
          name: 'Baked ziti with Italian sausage + garlic bread',
          cuisine: 'italian',
          store: 'any',
          ingredients: {
            meat: ['Italian sausage (1 lb)'],
            pantry: ['ziti pasta', 'marinara sauce'],
            dairy: ['ricotta cheese', 'mozzarella cheese', 'parmesan'],
            bread: ['Italian bread'],
            produce: ['garlic', 'fresh basil (optional)']
          },
          notes: 'Can assemble ahead and bake before dinner',
          instructions: [
            'Preheat oven to 375°F',
            'Cook ziti per package, drain',
            'Brown Italian sausage in large pan, breaking into pieces',
            'Add marinara sauce to sausage, simmer 5 min',
            'Mix cooked pasta with ricotta, half the mozzarella, sauce mixture',
            'Transfer to baking dish, top with remaining mozzarella and parmesan',
            'Bake covered 25 min, uncover and bake 10 more min until bubbly',
            'Make garlic bread: spread butter + minced garlic on bread, broil 3 min',
            'Let ziti rest 5 min before serving with garlic bread'
          ]
        }
      ],
      quick: [
        {
          name: 'Frozen orange chicken + rice + vegetables',
          cuisine: 'asian',
          store: 'any',
          ingredients: {
            frozen: ['orange chicken (like Trader Joe\'s or store brand)'],
            produce: ['broccoli or snap peas (fresh or frozen)'],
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
          name: 'Frozen lasagna + salad',
          cuisine: 'italian',
          store: 'any',
          ingredients: {
            frozen: ['lasagna (any brand)'],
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
          name: 'Pasta with jarred sauce + meatballs + salad',
          cuisine: 'italian',
          store: 'any',
          ingredients: {
            pantry: ['fresh or dried pasta', 'marinara sauce'],
            frozen: ['frozen meatballs'],
            produce: ['salad greens']
          },
          notes: 'Quick and satisfying',
          instructions: [
            'Bring large pot of salted water to boil',
            'Heat marinara sauce in separate pan over medium heat',
            'Cook frozen meatballs per package (microwave or add to sauce)',
            'Add pasta to boiling water, cook per package (2-3 min fresh, 8-10 min dried)',
            'Drain pasta, toss with sauce and meatballs',
            'Serve with simple green salad on the side'
          ]
        },
        {
          name: 'Sheet pan quesadillas with beans',
          cuisine: 'mexican',
          store: 'any',
          ingredients: {
            pantry: ['flour tortillas', 'canned black beans'],
            dairy: ['shredded cheese (Mexican blend or cheddar)', 'sour cream (optional)'],
            produce: ['salsa', 'avocado (optional)']
          },
          notes: 'Quick weeknight meal, 25 minutes',
          instructions: [
            'Preheat oven to 425°F',
            'Lay tortillas on sheet pan, fill half with cheese and drained beans',
            'Fold tortillas over, brush tops with oil',
            'Bake 12-15 minutes until golden and crispy',
            'Cut into wedges, serve with salsa, sour cream, avocado'
          ]
        },
        {
          name: 'Rotisserie chicken tacos',
          cuisine: 'mexican',
          store: 'any',
          ingredients: {
            meat: ['rotisserie chicken (from deli)'],
            pantry: ['taco shells or tortillas', 'taco seasoning'],
            produce: ['lettuce', 'tomato', 'avocado (optional)'],
            dairy: ['shredded cheese', 'sour cream']
          },
          notes: 'Uses pre-cooked chicken, 15 minutes',
          instructions: [
            'Shred rotisserie chicken, warm in pan with taco seasoning',
            'Heat taco shells/tortillas per package',
            'Chop lettuce and tomatoes',
            'Assemble tacos with chicken, lettuce, tomato, cheese, sour cream',
            'Serve with avocado slices if desired'
          ]
        },
        {
          name: 'Stir-fry with frozen vegetables + rice',
          cuisine: 'asian',
          store: 'any',
          ingredients: {
            meat: ['chicken breast or tofu (1 lb)'],
            frozen: ['frozen stir-fry vegetable mix'],
            pantry: ['rice', 'soy sauce', 'garlic', 'ginger', 'oil'],
            produce: ['green onions (optional)']
          },
          notes: 'Quick and customizable, 25 minutes',
          instructions: [
            'Start rice: 1 cup rice + 2 cups water, simmer 15-18 min',
            'Cut chicken/tofu into bite-sized pieces',
            'Heat oil in large pan or wok over high heat',
            'Cook chicken/tofu until done, remove from pan',
            'Add frozen vegetables, stir-fry 5-7 minutes',
            'Return chicken/tofu to pan, add soy sauce, minced garlic, ginger',
            'Stir-fry 2 more minutes, serve over rice'
          ]
        },
        {
          name: 'Grilled cheese + tomato soup',
          cuisine: 'comfort',
          store: 'any',
          ingredients: {
            bread: ['sandwich bread'],
            dairy: ['cheddar or American cheese', 'butter'],
            pantry: ['canned tomato soup']
          },
          notes: 'Classic kid-friendly meal, 15 minutes',
          instructions: [
            'Heat tomato soup per can instructions',
            'Butter one side of each bread slice',
            'Place cheese between bread slices, buttered sides out',
            'Cook in pan over medium heat 3-4 min per side until golden',
            'Serve grilled cheese with hot tomato soup for dipping'
          ]
        }
      ],
      medium: [
        {
          name: 'Homemade chili + cornbread',
          cuisine: 'comfort',
          store: 'any',
          ingredients: {
            meat: ['ground turkey or beef (1 lb)'],
            pantry: ['beans', 'diced tomatoes', 'cornbread mix', 'mild chili spices'],
            produce: ['onion']
          },
          notes: 'Great leftovers for lunches',
          instructions: [
            'Brown ground meat in large pot over medium heat, breaking it up (8-10 min)',
            'Add diced onion, cook until softened (5 min)',
            'Add diced tomatoes (2 cans), drained beans (2 cans), 1 cup water',
            'Season with chili powder, cumin, garlic powder, salt to taste',
            'Bring to boil, reduce heat and simmer 30 minutes, stirring occasionally',
            'Meanwhile, prepare cornbread per package instructions',
            'Usually: mix cornbread mix with egg and milk, pour in greased pan',
            'Bake at 400°F for 15-20 minutes until golden',
            'Serve chili hot with cornbread on the side'
          ]
        },
        {
          name: 'Chicken fajitas with peppers and onions',
          cuisine: 'mexican',
          store: 'any',
          ingredients: {
            meat: ['chicken breast (1.5 lbs)'],
            produce: ['bell peppers (3 colors)', 'onion', 'lime'],
            pantry: ['fajita seasoning', 'flour tortillas'],
            dairy: ['sour cream', 'shredded cheese']
          },
          notes: 'Fun interactive meal, 35 minutes',
          instructions: [
            'Slice chicken into strips, toss with fajita seasoning',
            'Slice bell peppers and onion into strips',
            'Heat oil in large skillet over high heat',
            'Cook chicken strips until browned and cooked through (6-8 min), set aside',
            'Add peppers and onions to pan, cook until tender and charred (8-10 min)',
            'Return chicken to pan, toss together',
            'Warm tortillas in dry skillet or microwave',
            'Serve with lime wedges, sour cream, cheese'
          ]
        },
        {
          name: 'Teriyaki salmon with roasted vegetables',
          cuisine: 'asian',
          store: 'any',
          ingredients: {
            meat: ['salmon fillets (4 pieces)'],
            produce: ['broccoli', 'carrots', 'bell peppers'],
            pantry: ['rice', 'teriyaki sauce', 'sesame seeds (optional)']
          },
          notes: 'Healthy and flavorful, 40 minutes',
          instructions: [
            'Preheat oven to 425°F',
            'Start rice: 1 cup rice + 2 cups water, simmer 15-18 min',
            'Chop vegetables, toss with oil, salt, pepper on sheet pan',
            'Roast vegetables 15 minutes',
            'Brush salmon with teriyaki sauce, place on sheet pan with vegetables',
            'Roast 12-15 more minutes until salmon is cooked through',
            'Serve salmon and vegetables over rice, drizzle with extra teriyaki',
            'Sprinkle with sesame seeds if desired'
          ]
        },
        {
          name: 'Spaghetti carbonara with Caesar salad',
          cuisine: 'italian',
          store: 'any',
          ingredients: {
            meat: ['bacon or pancetta (6-8 slices)'],
            pantry: ['spaghetti'],
            dairy: ['eggs (3)', 'parmesan cheese'],
            produce: ['garlic', 'salad greens for Caesar salad']
          },
          notes: 'Classic Italian, 30 minutes',
          instructions: [
            'Bring large pot of salted water to boil',
            'Cook spaghetti per package (usually 8-10 min)',
            'Meanwhile, dice and cook bacon/pancetta until crispy',
            'In bowl, whisk eggs with grated parmesan and black pepper',
            'Reserve 1 cup pasta water, drain spaghetti',
            'Toss hot pasta with bacon and fat, remove from heat',
            'Quickly stir in egg mixture, adding pasta water to create creamy sauce',
            'Serve immediately with extra parmesan and Caesar salad'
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

    # Get preferences
    cuisine_pref = schedule['cuisine_preference']&.downcase
    store_pref = schedule['store']&.downcase

    # Filter meals by preferences
    filtered_meals = {
      extensive: filter_meals(@meals[:extensive], cuisine_pref, store_pref),
      quick: filter_meals(@meals[:quick], cuisine_pref, store_pref),
      medium: filter_meals(@meals[:medium], cuisine_pref, store_pref)
    }

    # Fallback to all meals if filters resulted in empty arrays
    filtered_meals[:extensive] = @meals[:extensive] if filtered_meals[:extensive].empty?
    filtered_meals[:quick] = @meals[:quick] if filtered_meals[:quick].empty?
    filtered_meals[:medium] = @meals[:medium] if filtered_meals[:medium].empty?

    # Track which meals we've used to avoid repeats
    used_indices = { extensive: [], quick: [], medium: [] }

    days.each_with_index do |day, index|
      current_date = start_date + index

      category = if extensive_days.include?(day)
                   :extensive
                 elsif quick_days.include?(day)
                   :quick
                 else
                   :medium
                 end

      # Pick next unused meal, cycling through available meals
      available_meals = filtered_meals[category]
      meal_index = used_indices[category].size % available_meals.size
      meal = available_meals[meal_index]
      used_indices[category] << meal_index

      group_size = schedule.dig('group_sizes', day) ||
                   schedule.dig('group_sizes', 'other') || 5

      menu[day] = {
        date: current_date.strftime('%B %d'),
        meal: meal,
        group_size: group_size,
        category: category.to_s
      }
    end

    menu
  end

  def filter_meals(meals, cuisine_pref, store_pref)
    filtered = meals

    # Filter by cuisine if preference specified and not "varied" or "any"
    if cuisine_pref && !['varied', 'any', '', nil].include?(cuisine_pref)
      cuisine_filtered = meals.select { |m| m[:cuisine]&.downcase == cuisine_pref }
      filtered = cuisine_filtered unless cuisine_filtered.empty?
    end

    # Filter by store if preference specified and not "any"
    if store_pref && !['any', '', nil].include?(store_pref)
      store_filtered = filtered.select { |m| m[:store]&.downcase == 'any' || m[:store]&.downcase == store_pref }
      filtered = store_filtered unless store_filtered.empty?
    end

    filtered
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
      - Frozen burritos or quick meals
      - Sandwiches with leftover meats
      - Pre-made salads or wraps
    LUNCH
    
    File.write(filename, content)
    filename
  end

  def write_grocery_file(grocery_list, week_start, store_name = nil)
    filename = "grocery-list-#{week_start.strftime('%b-%d').downcase}.md"

    content = "# Grocery List - #{week_start.strftime('%B %d')} Week\n"
    if store_name && store_name != 'any'
      content += "*Organized by store sections (shopping at: #{store_name.split('_').map(&:capitalize).join(' ')})*\n\n"
    else
      content += "*Organized by store sections*\n\n"
    end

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
    'group_sizes' => { 'tuesday' => 3, 'other' => 5 },
    'cuisine_preference' => 'varied',
    'store' => 'any'
  }

  # Generate menu and grocery list
  menu = generator.generate_weekly_menu(week_start, schedule)
  grocery_list = generator.generate_grocery_list(menu)

  # Write files
  menu_file = generator.write_menu_file(menu, week_start)
  grocery_file = generator.write_grocery_file(grocery_list, week_start, schedule['store'])

  puts "Generated #{menu_file} and #{grocery_file}"
end

main if __FILE__ == $0