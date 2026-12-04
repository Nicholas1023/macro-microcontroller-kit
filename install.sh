#!/usr/bin/env bash
# Copyright (C) 2026 Nicholas Lim.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

set -euo pipefail

bold=$(printf "\033[1m")
blue=$(printf "\033[34m")
green=$(printf "\033[32m")
red=$(printf "\033[31m")
reset=$(printf "\033[0m")

echo ${bold}${blue}Macro Microcontroller Kit Version 0.0.3 Installer. Copyright \(C\) 2026 Nicholas Lim.${reset}
echo This script will automate the installation for Macro Microcontroller Kit.

while true; do
    read -p "Would you like to install Macro Microcontroller Kit? (Y/n): " install </dev/tty
    if [[ "${install,,}" == "y" ]]; then
        echo Please read the following important information:
        cat << EOF 

Copyright (C) 2026 Nicholas Lim.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    https://www.apache.org/licenses/LICENSE-2.0
    
Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.

EOF
        while true; do
            read -p "Do you accept the above notice? (Y/n): " license </dev/tty
            if [[ "${license,,}" == "y" ]]; then
                echo Installing Macro Microcontroller Kit...
                {
                    curl -L "https://raw.githubusercontent.com/Nicholas1023/macro-microcontroller-kit/main/macro-microcontroller-kit.sh" -o ~/macro-microcontroller-kit.sh
                    chmod +x ~/macro-microcontroller-kit.sh
                } || {
                    echo ${red}Installation unsuccessful. Please try again, or create an issue at https://github.com/Nicholas1023/macro-microcontroller-kit/issues.${reset}
                    exit 1
                }
                echo ${green}Macro Microcontroller Kit installed successfully. You may uninstall by removing the macro-microcontroller-kit.sh file.${reset}
                echo "You may run Macro Microcontroller Kit with ~/macro-microcontroller-kit.sh. Thank you for installing!"
                exit 0
            elif [[ "${license,,}" == "n" ]]; then
                echo Exiting installation process...
                exit 0
            fi
        done
    elif [[ "${install,,}" == "n" ]]; then
        echo Exiting installation process...
        exit 0
    fi
done