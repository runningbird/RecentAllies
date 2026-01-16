# Recent Allies - WoW Addon

A World of Warcraft addon that allows you to track and add notes to players you've recently encountered.

## Features

- **Automatic Tracking**: Automatically tracks players you:
  - Group with in parties or raids
  - Target (friendly players only)
  - Encounter in the world

- **Note Management**: Add personal notes to remember important details about each player

- **Easy Access**:
  - Minimap button for quick access
  - Slash commands: `/ra` or `/recentallies`

- **Player Information**: View:
  - Player name and realm
  - Class (with color coding)
  - Time since last seen
  - Your personal notes

- **Data Management**:
  - Stores up to 50 recent allies (configurable)
  - Clear all entries with one click
  - Delete individual entries

## Installation

1. Download or clone this repository
2. Copy the `RecentAllies` folder to your WoW addons directory:
   - **Windows**: `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns\`
   - **Mac**: `/Applications/World of Warcraft/_retail_/Interface/AddOns/`
   - **Linux**: `~/.wine/drive_c/Program Files (x86)/World of Warcraft/_retail_/Interface/AddOns/`

3. Restart World of Warcraft or reload your UI (`/reload`)

## Usage

### Opening the Addon

- Click the minimap button (notepad icon)
- Type `/ra` or `/recentallies` in chat

### Adding/Editing Notes

1. Click on any player in the list
2. Enter your note in the text box
3. Click "Save" or press Enter
4. Click "Delete" to remove the player from your list

### Clearing All Data

Click the "Clear All" button at the bottom of the main window to remove all tracked allies.

## Configuration

Currently, the addon tracks up to 50 recent allies. You can modify this in the saved variables:

1. Close World of Warcraft
2. Edit `WTF/Account/[YourAccount]/SavedVariables/RecentAllies.lua`
3. Change the `maxEntries` value
4. Restart WoW

## Files

- `RecentAllies.toc` - Addon manifest file
- `RecentAllies.lua` - Core addon logic and functionality
- `RecentAllies.xml` - UI frame definitions

## Saved Data

All data is saved per-account in:
`WTF/Account/[YourAccount]/SavedVariables/RecentAllies.lua`

## Version

**Current Version**: 1.0.0  
**Compatible with**: WoW Retail (The War Within - 11.0.2+)

## Support

If you encounter any issues or have suggestions, please report them!

## License

Free to use and modify for personal use.
