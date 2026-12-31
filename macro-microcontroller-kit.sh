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

set -o pipefail
command="${1,,}"
variablelist=("LED1" "LED2" "LED3" "IO1" "IO2" "IO3" "BELL" "MOTOR")
shift

bold=$(printf "\033[1m")
cyan=$(printf "\033[36m")
green=$(printf "\033[32m")
blue=$(printf "\033[34m")
red=$(printf "\033[31m")
reset=$(printf "\033[0m")

install() {
    echo ${bold}Note:${reset} You may be prompted to authenticate as the following actions require root.
    echo Reseting /dev/$port to BOOTSEL mode...
    mountdir="/mnt/macro-microcontroller"
    sudo stty -F "/dev/$port" 1200
    sleep 3
    device=$(lsblk -rpn -o NAME,LABEL | awk '$2=="RPI-RP2" {print $1; exit}')
    if [[ -n $device ]]; then
        echo Making mount directory...
        sudo mkdir -p $mountdir
        sleep 2
        echo Mounting $device to directory...
        sudo mount -t vfat "$device" $mountdir
        sleep 2
        if [[ "$1" == "basic" ]]; then
            echo Downloading macro-microcontroller-basic-0.0.3.uf2 to $device...
            type="Macro Microcontroller BASIC"
            sudo curl -o "$mountdir/macro-microcontroller-basic-0.0.3.uf2" -fL "https://github.com/Nicholas1023/macro-microcontroller-2/releases/download/v0.0.3/macro-microcontroller-basic-0.0.3.uf2"
        else
            echo Downloading macro-microcontroller-dos-0.0.3.uf2 to $device...
            type="Macro Microcontroller DOS"
            sudo curl -o "$mountdir/macro-microcontroller-dos-0.0.3.uf2" -fL "https://github.com/Nicholas1023/macro-microcontroller-2/releases/download/Macro_Microcontroller_DOS_v0.0.3/macro-microcontroller-dos-0.0.3.uf2"
        fi
        echo Unmounting $device...
        sudo umount $mountdir
        echo Removing mount directory...
        sudo rm -r $mountdir
        echo $type installation complete.
    else
        echo ${red}Device not detected. Did you enter the correct port name?${reset}
        exit 2
    fi
}

program() {
    echo ${bold}Note:${reset} You may be prompted to authenticate as the following actions require root.
    echo Connecting to /dev/$port...
    {
        sudo stty -F "/dev/$port" 115200 cs8 -cstopb -parenb raw -echo
    } || {
        echo ${red}Connection to /dev/$port failed.${reset}
        exit 2
    }
    echo Sending contents of $1...
    cat $1 > "/dev/$port"
    echo Sending complete.
}

serial() {
    echo ${bold}Note:${reset} You may be prompted to authenticate as the following actions require root.
    echo Connecting to /dev/$port...
    {
        sudo stty -F "/dev/$port" 115200 cs8 -cstopb -parenb raw -echo
    } || {
        echo ${red}Connection to /dev/$port failed.${reset}
        exit 2
    }
    echo Maro Microcontroller Kit Serial Terminal. Press ^C to close this terminal.
    while true; do
        cat "/dev/$port" & id=$!
        read -p "${bold}${cyan}/dev/$port> ${reset}" text
        echo "$text" > /dev/$port
        sleep 0.5
        kill "$id" 2>/dev/null
        wait "$id" 2>/dev/null
    done
}

validate() {
    if [[ -f "$1" ]]; then
        lineno=0
        sourceflag=0
        statementlist=("PRINT" "LET" "INPUT" "GPIO" "LSVAR" "END" "EXIT" "KEY" "REM" "")
        operationlist="="
        echo Checking for invalid Macro Microcontroller BASIC statements and variables...
        while read -r line || [[ -n "$line" ]]; do
            statementflag=1
            variableflag=1
            ((lineno+=1))
            line="${line%$'\r'}"
            whitespace="${line##*[![:space:]]}"
            line="${line%$whitespace}"
            for statement in "${statementlist[@]}"; do
                if [[ "${line,,}" == "${statement,,} "* || "${line,,}" == "${statement,,}" ]]; then
                    statementflag=0
                    break
                fi
            done
            if [[ $statementflag -eq 1 ]]; then
                sourceflag=1
                echo ${red}File "$1": Line $lineno: Invalid statement -\> "$line"${reset}
            fi
            if [[ "${line,,}" == "gpio "* ]]; then
                for variable in "${variablelist[@]}"; do
                    if [[ "${line,,}" == "gpio ${variable,,}" ]]; then
                        variableflag=0
                        break
                    fi
                done
            else
                variableflag=0
            fi
            if [[ $variableflag -eq 1 ]]; then
                sourceflag=1
                echo ${red}File "$1": Line $lineno: Invalid variable for GPIO statement -\> "$line"${reset}
            fi
        done < "$1"
        if [[ $sourceflag -eq 0 ]]; then
            echo ${green}File "$1": No errors were found.${reset}
        fi
    else
        echo ${red}File not found. Did you enter the correct file path?${reset}
        exit 2
    fi
}

basic() {
    echo -e "${blue}Macro Microcontroller BASIC Version 0.0.3 Interactive Shell.${reset}\nTo exit, press Ctrl+C or type 'EXIT'.\n${green}Ready.${reset}"
    lineno=0
    varname=""
    varvalue=""
    while true; do
        ((lineno+=10))
        read -p "${cyan}${lineno} ${reset}" input </dev/tty
        statement=${input%% *}
        rawarg=${input#* }
        arg=${rawarg#\"}
        arg=${arg%\"}
        case "${statement,,}" in
            print)
                if [[ "${rawarg,,}" == "bell" ]]; then
                    echo BELL set to 1
                    sleep 0.1
                elif [[ "${rawarg,,}" == "rnd" ]]; then
                    echo $(awk "BEGIN {srand(); printf \"%.6f\", rand()}")
                elif [[ "$rawarg" == "$varname" ]]; then
                    echo "$varvalue"
                elif [[ "$rawarg" == "\""*"\"" ]]; then
                    echo $arg
                fi
                ;;
            gpio)
                variableflag=0
                for variable in "${variablelist[@]}"; do
                    if [[ "${rawarg,,}" == "${variable,,}" ]]; then
                        variableflag=1
                    fi
                done
                if [[ "$variableflag" == 1 ]]; then
                    echo ${rawarg^^} set to 1
                    sleep 1
                else
                    echo ${red}Error: Invalid GPIO pin number. Valid pins: IO1, IO2, IO3, LED1, LED2, LED3, BELL, MOTOR${reset}
                fi
                ;;
            input)
                varname="$rawarg"
                read -p "${cyan}$rawarg? ${reset}" varvalue </dev/tty
                ;;
            lsvar)
                if [[ "$varname" != "" ]]; then
                    echo Variable ${varname} with value ${varvalue}
                fi
                ;;
            key)
                echo KEY statement is not available in this shell.
                ;;
            let)
                varname=${rawarg%% *}
                opvalue=${arg#* }
                varvalue=${opvalue#=}
                varvalue="${varvalue#"${varvalue%%[![:space:]]*}"}"
                if [[ "${varvalue,,}" == "rnd" ]]; then
                    varvalue=$(awk "BEGIN {srand(); printf \"%.6f\", rand()}")
                else
                    varvalue=${varvalue#\"}
                    varvalue=${varvalue%\"}
                fi
                ;;
            rem)
                :
                ;;
            end)
                lineno=0
                varname=""
                varvalue=""
                echo ${green}Ready.${reset}
                ;;
            exit)
                break
                ;;
            *)
                echo ${red}Error: Invalid statement.${reset}
                ;;
        esac
    done
    exit 0
}

create() {
    if [[ "${2,,}" == "example" ]]; then
        echo Downloading example program...
        curl -o "$1" -fL "https://raw.githubusercontent.com/Nicholas1023/macro-microcontroller-2/refs/heads/main/Firmware%20Files/example.bas"
        echo Example file created. File path: "$1"
    else
        touch $1
        > $1
        echo Empty file created. File path: "$1"
    fi
}

echo ${bold}${blue}Macro Microcontroller Kit Version 0.0.5. Copyright \(C\) 2026 Nicholas Lim.${reset}

case "$command" in
    install)
        while getopts "f:p:" firmware; do
            case "$firmware" in
                f)
                    mode="${OPTARG,,}"
                    ;;
                p)
                    port="$OPTARG"
                    ;;
                *)
                    echo ${red}Invalid argument. Run "help" for a list of valid ones.${reset}
                    exit 1
                    ;;
            esac
        done
        if [[ -n "$mode" && -n "$port" ]]; then
            if [[ "$mode" == "basic" || "$mode" == "dos" ]]; then
                install "$mode" "$port"
            else
                echo Invalid argument for "-f". Use either "BASIC" or "DOS".
            fi
            exit 0
        elif [[ -z "$mode" || -z "$port" ]]; then
            echo ${red}Missing argument. Run "help" for a list of valid ones.${reset}
            exit 1
        fi
        ;;
    help | "")
        cat << EOF
A CLI script for programming and managing Macro Microcontroller 2 boards.

${bold}${green}Usage:${reset} macro-microcontroller-kit.sh [commands] [arguments]

${bold}${green}Commands:${reset}
${cyan}basic${reset}       Start an interactive Macro Microcontroller BASIC shell.
${cyan}create${reset}      Create a new or overwrite an existing Macro Microcontroller BASIC file.
            Usage: macro-microcontroller-kit.sh create -c <file> -m [mode]
${cyan}docs${reset}        Open the Macro Microcontroller 2 Documentation in your browser.
${cyan}help${reset}        Show available commands and arguments.
${cyan}install${reset}     Download and install the firmware onto a device.
            Usage: macro-microcontroller-kit.sh install -p <port> -f <firmware>
${cyan}program${reset}     Upload a Macro Microcontroller BASIC program to a device.
            Usage: macro-microcontroller-kit.sh program -p <port> -c <file>
${cyan}serial${reset}      Start a serial terminal for communicating with a device.
            Usage: macro-microcontroller-kit.sh serial -p <port>
${cyan}uninstall${reset}   Uninstall Macro Microcontroller Kit.
${cyan}update${reset}      Update Macro Microcontroller Kit installation.
${cyan}validate${reset}    Validate a Macro Microcontroller BASIC program.
            Usage: macro-microcontroller-kit.sh validate -c <file>
${cyan}version${reset}     Show version and copyright information.

${bold}${green}Arguments:${reset}
${cyan}-c${reset}          Path to source code file.
${cyan}-f${reset}          Firmware to install.
            Expected value: BASIC or DOS
${cyan}-m${reset}          File creation mode. Defaults to empty.
            Expected value: empty or example
${cyan}-p${reset}          Device serial port without the /dev/ prefix.
            Expected value: ttyS*, ttyACM* or ttyUSB*
EOF
        exit 0
        ;;
    program)
        while getopts "c:p:" file; do
            case "$file" in
                c)
                    filename="$OPTARG"
                    ;;
                p)
                    port="$OPTARG"
                    ;;
                *)
                    echo ${red}Invalid argument. Run "help" for a list of valid ones.${reset}
                    exit 1
                    ;;
            esac
        done
        if [[ -n "$filename" && -n "$port" ]]; then
            program "$filename" "$port"
            exit 0
        else
            echo ${red}Missing argument. Run "help" for a list of valid ones.${reset}
            exit 1
        fi
        ;;
    create)
        while getopts "c:m:" file; do
            case "$file" in
                c)
                    filename="$OPTARG"
                    ;;
                m)
                    mode="$OPTARG"
                    ;;
                *)
                    echo ${red}Invalid argument. Run "help" for a list of valid ones.${reset}
                    exit 1
                    ;;
            esac
        done
        if [[ -n "$filename" ]]; then
            mode=${mode:-"empty"}
            if [[ "$mode" == "example" || "$mode" == "empty" ]]; then
                create "$filename" "$mode"
                exit 0
            else
                echo Invalid argument for "-m". Use either "empty" or "example".
            fi
        else
            echo ${red}Missing argument. Run "help" for a list of valid ones.${reset}
            exit 1
        fi
        ;;
    serial)
        while getopts "p:" portname; do
            case "$portname" in
                p)
                    port="$OPTARG"
                    ;;
                *)
                    echo ${red}Invalid argument. Run "help" for a list of valid ones.${reset}
                    exit 1
                    ;;
            esac
        done
        if [[ -n "$port" ]]; then
            serial "$port"
            exit 0
        else
            echo ${red}Missing argument. Run "help" for a list of valid ones.${reset}
            exit 1
        fi
        ;;
    update)
        echo Updating Macro Microcontroller Kit...
        echo Note: You may be prompted to authenticate as the following actions require root.
        {
            echo Downloading macro-microcontroller-kit.sh...
            sudo curl -L "https://raw.githubusercontent.com/Nicholas1023/macro-microcontroller-kit/main/macro-microcontroller-kit.sh" -o /usr/bin/macro-microcontroller-kit.sh
            echo Adding execute permission to macro-microcontroller-kit.sh...
            sudo chmod +x /usr/bin/macro-microcontroller-kit.sh
        } || {
            echo -e "${red}Update unsuccessful. Please try again, or create an issue at\nhttps://github.com/Nicholas1023/macro-microcontroller-kit/issues.${reset}"
            exit 3
        }
        echo ${green}Macro Microcontroller Kit updated successfully.${reset}
        ;;
    uninstall)
        while true; do
            read -p "This will uninstall Macro Microcontroller Kit. Would you like to continue? (Y/n): " uninstall </dev/tty
            if [[ "${uninstall,,}" == "y" ]]; then
                {
                    echo Note: You may be prompted to authenticate as the following actions require root.
                    echo Removing macro-microcontroller-kit.sh...
                    sudo rm /usr/bin/macro-microcontroller-kit.sh
                } || {
                    echo -e "${red}Uninstallation unsuccessful. Please try again, or create an issue at\nhttps://github.com/Nicholas1023/macro-microcontroller-kit/issues.${reset}"
                    exit 3
                }
                echo ${green}Uninstallation successful. Thank you trying Macro Microcontroller Kit!${reset}
                break
            elif [[ "${uninstall,,}" == "n" ]]; then
                echo Exiting uninstaller... Your installation was not modified.
                break
            fi
        done
        exit 0
        ;;
    basic)
        basic
        exit 0
        ;;
    validate)
        while getopts "c:" file; do
            case "$file" in
                c)
                    filename="$OPTARG"
                    ;;
                *)
                    echo ${red}Invalid argument. Run "help" for a list of valid ones.${reset}
                    exit 1
                    ;;
            esac
        done
        if [[ -n "$filename" ]]; then
            validate "$filename"
            exit 0
        else
            echo ${red}Missing argument. Run "help" for a list of valid ones.${reset}
            exit 1
        fi
        ;;
    docs)
        echo Launching Macro Microcontroller 2 Documentation in your browser...
        python -m webbrowser https://nicholas1023.github.io/macro-microcontroller-2
        exit 0
        ;;
    version)
        exit 0
        ;;
    *)
        echo ${red}Invalid command. Run "help" for a list of valid ones.${reset}
        exit 1
        ;;
esac