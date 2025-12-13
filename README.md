# Notes & Automated Weekly Menu System

This repository serves as a personal notes collection and automated weekly menu planning system.

## Features

### Automated Weekly Menu Generation
Every Friday at 8 PM, a GitHub Action automatically:
- Generates a weekly meal plan optimized for your schedule
- Creates an organized grocery list by store sections
- Submits a pull request for review and customization

### How It Works

1. **Schedule Input (Optional)**
   - Create a new issue using the "Weekly Schedule Input" template
   - Customize your availability for the upcoming week
   - The menu generator uses the most recent schedule issue

2. **Automatic Generation**
   - GitHub Action runs every Friday evening (.github/workflows/weekly-menu.yml:6)
   - Reads your latest schedule issue or uses defaults
   - Generates menu files (menus-*.md) and grocery lists (grocery-list-*.md)
   - Creates a PR for review

3. **Review & Merge**
   - Review the generated menu and grocery list in the PR
   - Edit directly in the PR if needed
   - Merge when satisfied
   - Start your week with a plan!

## Creating a Schedule Issue

To customize your weekly menu:

1. Go to **Issues** → **New Issue**
2. Select **"Weekly Schedule Input"** template
3. Fill in the YAML schedule with your availability:

```yaml
week_of: "2024-12-21"
extensive_days: ["saturday", "sunday", "monday"]  # Days when you're home in afternoons
quick_days: ["tuesday", "thursday", "friday"]     # Busy days needing quick meals
medium_days: ["wednesday"]                        # Open cooking days

group_sizes:
  tuesday: 3        # Just you + 2 kids
  other: 5          # Typical family size other days

special_notes: ""   # Any special considerations
```

4. Submit the issue - no need to close it
5. The next Friday, the generator will use this schedule

## Default Schedule

If no custom schedule issue is provided, these defaults are used:
- **Extensive cooking days:** Saturday, Sunday, Monday
- **Quick meal days:** Tuesday, Thursday, Friday
- **Medium effort days:** Wednesday
- **Group sizes:** 3 people on Tuesday, 5 people other days

## Manual Trigger

You can manually trigger menu generation:
1. Go to **Actions** → **Generate Weekly Menu**
2. Click **Run workflow**
3. Select branch and run

## File Structure

```
.
├── .github/
│   ├── workflows/
│   │   └── weekly-menu.yml           # Automated workflow
│   └── ISSUE_TEMPLATE/
│       └── weekly-schedule.md        # Issue template for schedules
├── scripts/
│   ├── generate_menu.rb              # Menu generation script
│   └── generate_menu.py              # Alternative Python version
├── menus-*.md                        # Generated weekly menus
├── grocery-list-*.md                 # Generated grocery lists
└── README.md                         # This file
```

## Notes Section

This repo also serves as a general notes repository for any markdown notes, diagrams, or documentation.

