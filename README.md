# GiveItem Script

Replaces the basic /giveitem and additem from ox_inventory with these + adds discord logging

## Features

✨ **Easy Item Distribution** - Simple admin command to give items to players
📋 **Discord Logging** - Optional Discord webhook integration for audit trails
🛡️ **Validation** - Input validation for player IDs, item names, and quantities
💬 **System Messages** - Informative feedback to both admins and players
🔧 **Simple Setup** - Easy configuration via server.cfg

## Requirements

- **ESX (es_extended)** - Extended framework for FiveM
- **OX Inventory (ox_inventory)** - Modern inventory system
- **OX Lib (ox_lib)** - Utility library for notifications

## Installation

1. Download the script and place it in your resources folder:
   ```bash
   git clone https://github.com/yourusername/giveitem resources/giveitem
   ```

2. Add to your `server.cfg`:
   ```cfg
   ensure giveitem
   set discord_webhook_giveitem "https://discord.com/api/webhooks/YOUR_WEBHOOK_URL"
   ```

3. Restart your server or use `refresh` and `start giveitem`

## Usage

### Command
```
/giveitem [Player ID] [Item Name] [Amount]
```

### Examples
```
/giveitem 1 phone 1
/giveitem 5 money 1000
/giveitem 3 bread 10
```

## Configuration

Configure via your `server.cfg`:

```cfg
# Discord Webhook URL (optional)
set discord_webhook_giveitem "https://discord.com/api/webhooks/YOUR_WEBHOOK_URL"
```

**Discord Logging**: If a webhook URL is provided, all item transactions will be logged to Discord with:
- Admin name and ID
- Player name and ID
- Item name and quantity
- Timestamp

If no webhook is configured, Discord logging is disabled and a warning will be shown in console.

## Error Handling

The script validates:
- Player ID exists and is valid
- Item name is not empty
- Amount is greater than 0
- Correct number of arguments (3 required)

Users receive system messages for:
- Successful item transfers
- Invalid inputs
- Failed transactions (with reason)

## Author

Created by Jaime

## Version

1.0.0

## License

Feel free to modify and use as needed for your server.

---

**Questions or Issues?** Feel free to open an issue on GitHub!
