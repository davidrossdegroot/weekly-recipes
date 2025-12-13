# Claude Context: Notes Repository

This file provides context about this repository to help Claude assist more effectively.

## Repository Purpose

This is a dual-purpose repository:
1. **Personal notes collection** - Markdown files, diagrams, documentation
2. **Automated weekly menu system** - Generates meal plans and grocery lists

## Automated Weekly Menu System

### Architecture

The system uses GitHub Actions to automate meal planning:

- **Workflow**: `.github/workflows/weekly-menu.yml`
  - Runs every Friday at 8 PM (cron: `0 20 * * 5`)
  - Can be triggered manually via workflow_dispatch
  - Uses Ruby 3.1 to run the generation script

- **Generation Script**: `scripts/generate_menu.rb` (primary), `scripts/generate_menu.py` (alternative)
  - Reads the most recent GitHub issue with label `weekly-schedule`
  - Parses YAML schedule data from the issue body
  - Generates two files: `menus-<date>.md` and `grocery-list-<date>.md`
  - Creates a PR with the generated files

- **Issue Template**: `.github/ISSUE_TEMPLATE/weekly-schedule.md`
  - Users create issues to customize their weekly schedule
  - Contains YAML with:
    - `extensive_days`: Days with afternoon availability for longer cooking
    - `quick_days`: Busy days needing quick/frozen meals
    - `medium_days`: Standard cooking days
    - `group_sizes`: Number of people (3 on Tuesdays, 5 other days)
    - Optional dietary preferences and meal requests

### Default Schedule Logic

When no custom issue exists:
- **Extensive cooking**: Saturday, Sunday, Monday (home in afternoons)
- **Quick meals**: Tuesday, Thursday, Friday (busy days)
- **Medium effort**: Wednesday
- **Tuesday special case**: Only 3 people, kid-friendly (less spicy)

### User Workflow

1. User creates a schedule issue (optional)
2. Friday 8 PM: Action runs automatically
3. PR is created with generated menu + grocery list
4. User reviews, edits if needed, and merges
5. Issue remains open for historical reference (used again next week if no new issue)

## File Patterns

- `menus-*.md` - Generated weekly meal plans
- `grocery-list-*.md` - Generated shopping lists organized by store section
- `*.excalidraw` - Diagram files
- `*_questionnaire.md` - Forms or questionnaires
- General markdown notes

## When Helping Users

### Menu System Modifications
- Changes to generation logic: Edit `scripts/generate_menu.rb`
- Workflow changes: Edit `.github/workflows/weekly-menu.yml`
- Issue template changes: Edit `.github/ISSUE_TEMPLATE/weekly-schedule.md`

### Best Practices
- Don't modify generated menu/grocery files directly - they get regenerated
- Keep the issue template YAML structure consistent so the parser works
- Manual testing: Run `ruby scripts/generate_menu.rb` locally (needs GITHUB_TOKEN env var)

### Common Tasks
- Adjusting meal suggestions: Modify the recipe database in generate_menu.rb
- Changing schedule defaults: Update the default values in generate_menu.rb
- Adding new store sections to grocery list: Update the categorization logic
- Testing workflow: Use workflow_dispatch to trigger manually

## Current State

As of the last check, the repository has:
- Working GitHub Action setup
- Issue template for schedule input
- Both Ruby and Python generation scripts
- Example generated files (menus-dec-14.md, grocery-list-dec-14.md, etc.)
- Documentation in README.md
