# BX GiveCar (QBCore)

Admin-only `/givecar` command that grants a vehicle to a player by `citizenid`. Uses QBCore’s vehicle list and writes directly to the `player_vehicles` table via oxmysql.

## Features
- `/givecar [citizenid] [vehiclemodel]` with QBCore admin permission check
- Validates model against `QBCore.Shared.Vehicles`
- Generates random plates (ABC 123 pattern)
- Inserts vehicle with JSON props and hash into `player_vehicles`
- Notifies in-game and logs to console

## Requirements
- QBCore (with `@qb-core/shared/vehicles.lua`)
- oxmysql
- Database tables: `players` (with `citizenid`, `license`), `player_vehicles` (standard QBCore columns including `license`, `citizenid`, `vehicle`, `hash`, `mods`, `plate`, `garage`, `state`)

## Installation
1) Place this resource folder in your server resources (e.g., `resources/[qb]/bx_givecar`).
2) Ensure the resource in your server config: `ensure bx_givecar`.
3) Verify `fxmanifest.lua` points to `client.lua` and `server.lua` and includes `@qb-core/shared/vehicles.lua`.

## Usage
- In-game (admin only): `/givecar <citizenid> <vehiclemodel>`
  - Example: `/givecar QBC12345 sultan`
- From console: `givecar <citizenid> <vehiclemodel>` (same args, prints usage/errors to console)

## Notes / Customization
- Default garage is `pillboxgarage`; change in `server.lua` where the insert sets `garage`.
- Plate format is 3 letters + space + 3 digits; adjust `GeneratePlate()` in `server.lua` to fit your server rules.
- If you use a different permissions system, replace `QBCore.Functions.HasPermission(src, "admin")` with your check.
- The script uses `joaat(model)` for the hash; it will fall back to `GetHashKey` if `joaat` isn’t global.

## Troubleshooting
- “Invalid vehicle model”: confirm the model name matches `QBCore.Shared.Vehicles` keys.
- “Citizen ID not found”: ensure the `players` table has that `citizenid` and a `license` value.
- If notifications show garbled text, ensure your server encoding is UTF-8; adjust the strings in `server.lua` if needed.

## Files
- `fxmanifest.lua` – resource manifest for FiveM
- `server.lua` – command logic, DB insert, plate generation
- `client.lua` – placeholder (extend if you add client behavior)
