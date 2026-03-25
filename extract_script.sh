#!/bin/bash

# File: Pterodactyl Voxel Turf Egg - egg-voxelturf.json
# Author: Custom
# Date: 2026/03/18
# License: MIT License

# Install required dependencies for Voxel Turf
apt-get update
apt-get install -y libsdl2-2.0-0 libsdl2-net-2.0-0 lib32gcc1

## Download and install SteamCMD
cd /tmp
curl -sSL -o steamcmd.tar.gz https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz
mkdir -p /mnt/server/steamcmd
tar -xzvf steamcmd.tar.gz -C /mnt/server/steamcmd
cd /mnt/server/steamcmd

# SteamCMD fails otherwise for some reason, even running as root.
chown -R root:root /mnt
export HOME=/mnt/server

# Install game server using SteamCMD
./steamcmd.sh +force_install_dir /mnt/server +login anonymous +app_update ${SRCDS_APPID} $( [[ -z ${SRCDS_BETAID} ]] || printf %s "-beta ${SRCDS_BETAID}" ) $( [[ -z ${SRCDS_BETAPASS} ]] || printf %s "-betapassword ${SRCDS_BETAPASS}" ) validate +exit

# Set up 32 and 64 bit libraries
mkdir -p /mnt/server/.steam/sdk{32,64}
cp -v linux32/steamclient.so /mnt/server/.steam/sdk32/steamclient.so
cp -v linux64/steamclient.so /mnt/server/.steam/sdk64/steamclient.so

## Voxel Turf setup
# Check for successful installation and make the server binary executable
cd /mnt/server
if [[ ! -f "./vtserver" ]]; then
    echo -e "\n\nSteamCMD failed to install the Voxel Turf Dedicated Server!"
    echo -e "\tTry reinstalling the server again.\n"
    exit 1
else
    chmod +x vtserver
fi

# Create settings directory if it doesn't exist
mkdir -p /mnt/server/settings

# Create globalpermissions.txt file with admin if specified
if [[ -n "${ADMIN_STEAMID}" ]]; then
    echo "%ADMINS ;${ADMIN_STEAMID}" > /mnt/server/settings/globalpermissions.txt
    echo -e "Admin SteamID ${ADMIN_STEAMID} configured successfully!"
else
    echo '%ADMINS ;' > /mnt/server/settings/globalpermissions.txt
    echo -e "No Admin SteamID specified. You can configure it manually in settings/globalpermissions.txt"
fi

## Install Workshop Mods if specified
if [[ -n "${WORKSHOP_MODS}" ]]; then
    echo -e "\nInstalling Workshop Mods..."
    cd /mnt/server/steamcmd
    
    # Create workshop download directory
    mkdir -p /mnt/server/workshop
    
    # Build SteamCMD command for workshop items
    WORKSHOP_CMD="./steamcmd.sh +login anonymous +force_install_dir /mnt/server/workshop"
    
    # Parse comma-separated workshop IDs and add them to the command
    IFS=',' read -ra MOD_IDS <<< "${WORKSHOP_MODS}"
    for mod_id in "${MOD_IDS[@]}"; do
        # Trim whitespace
        mod_id=$(echo "$mod_id" | xargs)
        if [[ -n "$mod_id" ]]; then
            WORKSHOP_CMD="$WORKSHOP_CMD +workshop_download_item 404530 $mod_id"
        fi
    done
    
    WORKSHOP_CMD="$WORKSHOP_CMD +quit"
    
    # Execute the workshop download command
    eval $WORKSHOP_CMD
    
    # Create symbolic link for mods
    cd /mnt/server
    rm -rf mods
    ln -s workshop/steamapps/workshop/content/404530/ mods
    
    echo -e "Workshop Mods installation completed!"
else
    echo -e "\nNo Workshop Mods specified, skipping mod installation."
fi

# Create startup wrapper script
cat > /mnt/server/start.sh << 'EOFSCRIPT'
#!/bin/bash

# Install runtime dependencies if not already installed
if [ ! -f .dependencies_installed ]; then
    echo "Installing runtime dependencies..."
    apt-get update > /dev/null 2>&1
    apt-get install -y libsdl2-2.0-0 libsdl2-net-2.0-0 > /dev/null 2>&1
    touch .dependencies_installed
    echo "Dependencies installed successfully!"
fi

# Start the server
./vtserver --serverName "${SERVER_NAME}" --saveGame "${SAVE_GAME}" --publicGame ${PUBLIC_GAME} --dedicated ON --difficulty ${DIFFICULTY} --maxPlayers ${MAX_PLAYERS} --newGame ${NEW_GAME} --gameMode "${GAME_MODE}" --genmap ${MAP_WIDTH} ${MAP_HEIGHT} $(if [ -n "${RANDOM_SEED}" ]; then echo "--randomSeed \"${RANDOM_SEED}\""; fi) --port ${SERVER_PORT} $(if [ "${ENABLE_STEAM}" = "true" ]; then echo "--steam"; fi)
EOFSCRIPT

chmod +x /mnt/server/start.sh

echo -e "\nVoxel Turf Dedicated Server successfully installed!\n"
