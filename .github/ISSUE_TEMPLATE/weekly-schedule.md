---
name: Weekly Schedule Input
about: Provide your schedule for the upcoming week's menu generation
title: 'Weekly Schedule - Week of [DATE]'
labels: ['weekly-schedule']
assignees: []
---

## Week Information
**Week of:** [Enter start date, e.g., December 21, 2024]

## Schedule Overview
Replace the default schedule below with your actual availability:

```yaml
week_of: "2024-12-21"
extensive_days: ["saturday", "sunday", "monday"]  # Days when you're home in afternoons
quick_days: ["tuesday", "thursday", "friday"]     # Busy days needing quick meals
medium_days: ["wednesday"]                        # Open cooking days

group_sizes:
  tuesday: 3        # Just you + 2 kids
  other: 5          # Typical family size other days

# NEW: Cuisine and store preferences
cuisine_preference: "varied"  # Options: "varied", "mexican", "indian", "italian", "asian", "comfort", "mediterranean", or any other cuisine
store: "any"                  # Options: "any", "traders_joe", "whole_foods", "kroger", etc.

special_notes: ""   # Any special considerations (travel, events, dietary changes)

# Optional overrides:
dietary_preferences:
  spicy_tolerance: "low_on_tuesday"  # Kids don't love spicy
  avoid_ingredients: []               # Ingredients to avoid this week

meal_preferences:
  avoid_this_week: []                # Any meals to skip
  request_specific: []               # Specific meal ideas you want this week (e.g., "chicken tikka masala", "tacos")
```

## Notes
- The menu generator will use this schedule to create appropriate meals
- Extensive days get longer-cooking meals like stews and soups
- Quick days get frozen/easy options
- Tuesday meals are automatically kid-friendly (mild spices)
- Set `cuisine_preference` to focus on a specific cuisine type, or leave as "varied" for mixed styles
- Set `store` to match where you're shopping that week (affects product suggestions)
- Use `request_specific` to suggest your own meal ideas for the week
- The action runs Friday evenings and creates a PR for review

## Default Schedule (if not customized)
If you don't customize the YAML above, these defaults will be used:
- **Extensive cooking:** Saturday, Sunday, Monday  
- **Quick meals:** Tuesday, Thursday, Friday
- **Medium effort:** Wednesday
- **Group sizes:** 3 on Tuesday, 5 other days