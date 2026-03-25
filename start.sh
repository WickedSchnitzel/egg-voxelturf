#!/bin/bash
cd /home/container

# Update server if AUTO_UPDATE is enabled
if [ "${AUTO_UPDATE}" == "1" ]; then
    echo "========================================"
    echo "Checking for Voxel Turf server updates..."
    echo "========================================"
    
    if [ -n "${SRCDS_APPID}" ]; then
        if [ "${VALIDATE}" == "ON" ]; then
            echo "Running update with validation..."
            /home/container/steamcmd/steamcmd.sh +force_install_dir /home/container +login anonymous +app_update ${SRCDS_APPID} validate +quit
        else
            echo "Running update..."
            /home/container/steamcmd/steamcmd.sh +force_install_dir /home/container +login anonymous +app_update ${SRCDS_APPID} +quit
        fi
        echo "Update check complete."
    fi
    echo "========================================"
fi

# Update Workshop Mods if KEEP_MODS_UPDATED is enabled
if [ "${KEEP_MODS_UPDATED}" == "ON" ] && [ -n "${WORKSHOP_MODS}" ]; then
    echo "========================================"
    echo "Updating Workshop Mods..."
    echo "========================================"
    
    # Create workshop download directory
    mkdir -p /home/container/workshop
    
    # Build SteamCMD command for workshop items
    WORKSHOP_CMD="/home/container/steamcmd/steamcmd.sh +login anonymous +force_install_dir /home/container/workshop"
    
    # Parse comma-separated workshop IDs and add them to the command
    IFS=',' read -ra MOD_IDS <<< "${WORKSHOP_MODS}"
    for mod_id in "${MOD_IDS[@]}"; do
        # Trim whitespace
        mod_id=$(echo "$mod_id" | xargs)
        if [ -n "$mod_id" ]; then
            echo "Downloading/Updating Workshop item: $mod_id"
            WORKSHOP_CMD="$WORKSHOP_CMD +workshop_download_item 404530 $mod_id"
        fi
    done
    
    WORKSHOP_CMD="$WORKSHOP_CMD +quit"
    
    # Execute the workshop download command
    eval $WORKSHOP_CMD
    
    # Create symbolic link for mods if it doesn't exist
    if [ ! -L "/home/container/mods" ]; then
        rm -rf /home/container/mods
        ln -s /home/container/workshop/steamapps/workshop/content/404530/ /home/container/mods
    fi
    
    echo "Workshop Mods update completed!"
    echo "========================================"
fi

# Create serverscript.lua if it doesn't exist
mkdir -p "/home/container/savegames/${SAVE_GAME}"
if [ ! -f "/home/container/savegames/${SAVE_GAME}/serverscript.lua" ]; then
    echo "Creating default serverscript.lua for savegame: ${SAVE_GAME}"
    cat > "/home/container/savegames/${SAVE_GAME}/serverscript.lua" << 'EOFLUASCRIPT'
-- Voxel Turf Server Script
-- Minimal script to prevent server crashes
-- Based on wiki example: https://wiki.voxelturf.net/wiki/Running_a_Dedicated_Server#serverscript.lua

-- Set Message of the Day
local NH = turf.NetworkHandler.getInstance();
if NH then
    NH:setMessageOfTheDay("Welcome to the server!");
end

-- Custom function hooks (optional)
customFunc = customFunc or {};

-- Called when a new player joins for the first time
customFunc.OnNewPlayer_extra = function (GMS, P, I, PCr, W)
    print("New player joined: " .. tostring(P:getName()));
end

print("Server script loaded successfully!");
EOFLUASCRIPT
fi

# Handle NEW_GAME option - create new savegame with incremental number
if [ "${NEW_GAME}" == "ON" ] || [ "${NEW_GAME}" == "ON (creates new world)" ]; then
    echo "========================================"
    echo "NEW_GAME is ON - Creating new savegame..."
    echo "========================================"
    
    # Find next available savegame number
    COUNTER=2
    NEW_SAVE_NAME="${SAVE_GAME}"
    
    # If base savegame exists, find next number
    if [ -d "/home/container/savegames/${SAVE_GAME}" ]; then
        while [ -d "/home/container/savegames/${SAVE_GAME}${COUNTER}" ]; do
            COUNTER=$((COUNTER + 1))
        done
        NEW_SAVE_NAME="${SAVE_GAME}${COUNTER}"
        echo "Base savegame '${SAVE_GAME}' exists."
        echo "Creating new savegame: ${NEW_SAVE_NAME}"
    else
        echo "Creating first savegame: ${NEW_SAVE_NAME}"
    fi
    
    # Override SAVE_GAME variable with new name
    export SAVE_GAME="${NEW_SAVE_NAME}"
    echo "Active savegame: ${SAVE_GAME}"
    echo "========================================"
fi

# Set library path for SDL2
export LD_LIBRARY_PATH="/home/container/libs:${LD_LIBRARY_PATH}"

# Start the server
echo "Starting Voxel Turf Server..."
/home/container/vtserver --serverName "${SERVER_NAME}" --saveGame "${SAVE_GAME}" --publicGame ${PUBLIC_GAME} --dedicated ON --difficulty ${DIFFICULTY} --maxPlayers ${MAX_PLAYERS} --newGame ${NEW_GAME} --gameMode "${GAME_MODE}" --genmap ${MAP_WIDTH} ${MAP_HEIGHT} $(if [ -n "${RANDOM_SEED}" ]; then echo "--randomSeed \"${RANDOM_SEED}\""; fi) --port ${SERVER_PORT}
