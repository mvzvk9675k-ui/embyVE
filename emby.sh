#!/usr/bin/env bash
# Emby Installer for Proxmox LXC
# Author: Adapted from tteck's community script
# Hardcoded to version 4.9.1.80 Debian build
# License: MIT

APP="Emby"
var_tags="${var_tags:-media}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-2048}"
var_disk="${var_disk:-8}"
var_os="${var_os:-ubuntu}"
var_version="${var_version:-24.04}"
var_unprivileged="${var_unprivileged:-1}"

# Load utility functions (if any exist in your setup)
source <(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc)

header_info "$APP"
variables
color
catch_errors

function update_script() {
    header_info
    check_container_storage
    check_container_resources

    if [[ ! -d /opt/emby-server ]]; then
        msg_error "No ${APP} installation found!"
        exit
    fi

    msg_info "Stopping Emby Service"
    systemctl stop emby-server
    msg_ok "Stopped Service"

    msg_info "Downloading Emby v4.9.1.80 Debian build"
    wget -q https://github.com/MediaBrowser/Emby.Releases/releases/download/4.9.1.80/emby-server-deb_4.9.1.80_amd64.deb -O /tmp/emby.deb

    msg_info "Installing Emby"
    apt install -y /tmp/emby.deb

    msg_info "Starting Emby Service"
    systemctl start emby-server
    msg_ok "Started Service"
    msg_ok "Updated successfully to v4.9.1.80!"

    exit
}

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW} Access it using the following URL:${CL}"
echo -e "${TAB}${GATEWAY}${BGN}http://${IP}:8096${CL}"
