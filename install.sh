#!/usr/bin/env bash
echo Macro Microcontroller Kit Version 0.0.1 Installer. Copyright \(C\) 2026 Nicholas Lim.
echo This script will automate the installation for Macro Microcontroller Kit \(https://github.com/Nicholas1023/macro-microcontroller-kit\).
while true; do
    read -p "Would you like to install Macro Microcontroller Kit? (Y/n): " install
    if [[ "${install,,}" == "y" ]]; then
        cd ~
        curl -L "https://raw.githubusercontent.com/Nicholas1023/macro-microcontroller-kit/main/macro-microcontroller-kit.sh" -o ~/macro-microcontroller-kit.sh
        chmod +x ~/macro-microcontroller-kit.sh
        echo Macro Microcontroller Kit installed successfully. You may run Macro Microcontroller Kit with ~/macro-microcontroller-kit.sh.
        exit 0
    elif [[ "${install,,}" == "n" ]]; then
        echo Exiting installation process...
        exit 0
    fi
done