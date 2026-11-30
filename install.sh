#!/usr/bin/env bash
# Copyright (C) 2026 Nicholas Lim.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0

# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

echo Macro Microcontroller Kit Version 0.0.1 Installer. Copyright \(C\) 2026 Nicholas Lim.
echo This script will automate the installation for Macro Microcontroller Kit.

while true; do
    read -p "Would you like to install Macro Microcontroller Kit? (Y/n): " install </dev/tty
    if [[ "${install,,}" == "y" ]]; then
        echo Please read the following important information:
        echo -e '\nCopyright (C) 2026 Nicholas Lim.\n\nLicensed under the Apache License, Version 2.0 (the "License");\nyou may not use this file except in compliance with the License.\nYou may obtain a copy of the License at\n\n    https://www.apache.org/licenses/LICENSE-2.0\n\nUnless required by applicable law or agreed to in writing, software\ndistributed under the License is distributed on an "AS IS" BASIS,\nWITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.\nSee the License for the specific language governing permissions and\nlimitations under the License.\n'
        while true; do
            read -p "Do you accept the above notice? (Y/n): " license </dev/tty
            if [[ "${license,,}" == "y" ]]; then
                echo Installing Macro Microcontroller Kit...
                {
                    curl -L "https://raw.githubusercontent.com/Nicholas1023/macro-microcontroller-kit/main/macro-microcontroller-kit.sh" -o ~/macro-microcontroller-kit.sh
                    chmod +x ~/macro-microcontroller-kit.sh
                } || {
                    echo Installation unsuccessful. Please try again, or create an issue at https://github.com/Nicholas1023/macro-microcontroller-kit/issues.
                    exit 1
                }
                echo Macro Microcontroller Kit installed successfully. You may uninstall by removing the macro-microcontroller-kit.sh file.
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