# Tk_Revenge

A Roblox game project synced from Roblox Studio using [Rojo](https://rojo.space/).

## Project Structure

```
src/
├── ServerScriptService/     # Server-side scripts
├── StarterPlayer/
│   ├── StarterCharacterScripts/
│   └── StarterPlayerScripts/
├── StarterGui/              # GUI elements
├── ReplicatedStorage/       # Shared code accessible to client & server
└── ServerStorage/           # Server-only storage
```

## Setup & Syncing

### First Time Setup
1. Ensure you have [Rojo](https://rojo.space/) installed and the Rojo extension in Roblox Studio
2. Open your Roblox place in Roblox Studio
3. In Roblox Studio, open the Rojo plugin and connect to this project

### Syncing Scripts to GitHub
1. In Roblox Studio, use the Rojo plugin to sync/pull your scripts from the game into local files
2. Navigate to this project directory in your terminal
3. Stage and commit changes:
   ```bash
   git add .
   git commit -m "Update scripts from Roblox Studio"
   ```
4. Push to GitHub:
   ```bash
   git push origin main
   ```

### Syncing Scripts Back to Studio
1. Make changes locally or pull from GitHub
2. In Roblox Studio, use the Rojo plugin to sync the local files back into the game

## License

[Add your license here]
