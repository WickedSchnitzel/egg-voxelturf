#!/bin/bash

dpkg --add-architecture i386
apt-get update
apt-get install -y libsdl2-2.0-0:amd64 libsdl2-net-2.0-0:amd64 libsdl2-2.0-0:i386 libsdl2-net-2.0-0:i386 lib32gcc-s1

cd /tmp
curl -sSL -o steamcmd.tar.gz https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz
mkdir -p /mnt/server/steamcmd
tar -xzvf steamcmd.tar.gz -C /mnt/server/steamcmd
cd /mnt/server/steamcmd

chown -R root:root /mnt
export HOME=/mnt/server

./steamcmd.sh +force_install_dir /mnt/server +login anonymous +app_update ${SRCDS_APPID} $( [[ -z ${SRCDS_BETAID} ]] || printf %s "-beta ${SRCDS_BETAID}" ) $( [[ -z ${SRCDS_BETAPASS} ]] || printf %s "-betapassword ${SRCDS_BETAPASS}" ) validate +exit

mkdir -p /mnt/server/.steam/sdk{32,64}
cp -v linux32/steamclient.so /mnt/server/.steam/sdk32/steamclient.so
cp -v linux64/steamclient.so /mnt/server/.steam/sdk64/steamclient.so

cd /mnt/server
if [[ ! -f "./vtserver" ]]; then
    echo -e "\n\nSteamCMD failed to install the Voxel Turf Dedicated Server!"
    echo -e "\tTry reinstalling the server again.\n"
    exit 1
else
    chmod +x vtserver
fi

echo -e "\nCopying SDL2 libraries to server directory..."
mkdir -p /mnt/server/libs
cp -v /usr/lib/x86_64-linux-gnu/libSDL2-2.0.so.0* /mnt/server/libs/ 2>/dev/null || true
cp -v /usr/lib/x86_64-linux-gnu/libSDL2_net-2.0.so.0* /mnt/server/libs/ 2>/dev/null || true
ls -la /mnt/server/libs/
echo "SDL2 libraries copied (64-bit only)."

mkdir -p /mnt/server/settings

if [[ -n "${ADMIN_STEAMID}" ]]; then
    echo "%ADMINS ;${ADMIN_STEAMID}" > /mnt/server/settings/globalpermissions.txt
    echo -e "Admin SteamID ${ADMIN_STEAMID} configured successfully!"
else
    echo '%ADMINS ;' > /mnt/server/settings/globalpermissions.txt
    echo -e "No Admin SteamID specified. You can configure it manually in settings/globalpermissions.txt"
fi

if [[ -n "${WORKSHOP_MODS}" ]]; then
    echo -e "\nInstalling Workshop Mods..."
    cd /mnt/server/steamcmd
    mkdir -p /mnt/server/workshop
    WORKSHOP_CMD="./steamcmd.sh +login anonymous +force_install_dir /mnt/server/workshop"
    IFS=',' read -ra MOD_IDS <<< "${WORKSHOP_MODS}"
    for mod_id in "${MOD_IDS[@]}"; do
        mod_id=$(echo "$mod_id" | xargs)
        if [[ -n "$mod_id" ]]; then
            WORKSHOP_CMD="$WORKSHOP_CMD +workshop_download_item 404530 $mod_id"
        fi
    done
    WORKSHOP_CMD="$WORKSHOP_CMD +quit"
    eval $WORKSHOP_CMD
    cd /mnt/server
    rm -rf mods
    ln -s workshop/steamapps/workshop/content/404530/ mods
    echo -e "Workshop Mods installation completed!"
else
    echo -e "\nNo Workshop Mods specified, skipping mod installation."
fi

cat > /mnt/server/start.sh << 'EOFSCRIPT'
#!/bin/bash
cd /home/container

# Update server if AUTO_UPDATE is enabled
if [ "${AUTO_UPDATE}" == "1" ]; then
    echo "========================================"
    echo "Checking for Voxel Turf server updates..."
    echo "========================================"
    
    if [ -n "${SRCDS_APPID}" ]; then
        if [ "${VALIDATE}" == "1" ] || [ "${VALIDATE}" == "true" ]; then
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

# Set library path for SDL2
export LD_LIBRARY_PATH="/home/container/libs:${LD_LIBRARY_PATH}"

# Start the server
echo "Starting Voxel Turf Server..."
/home/container/vtserver --serverName "${SERVER_NAME}" --saveGame "${SAVE_GAME}" --publicGame ${PUBLIC_GAME} --dedicated ON --difficulty ${DIFFICULTY} --maxPlayers ${MAX_PLAYERS} --newGame ${NEW_GAME} --gameMode "${GAME_MODE}" --genmap ${MAP_WIDTH} ${MAP_HEIGHT} $(if [ -n "${RANDOM_SEED}" ]; then echo "--randomSeed \"${RANDOM_SEED}\""; fi) --port ${SERVER_PORT}
EOFSCRIPT

chmod +x /mnt/server/start.sh

echo -e "\nVoxel Turf Dedicated Server successfully installed!\n"
