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

set -o pipefail
command="${1,,}"
shift

install() {
    echo Note: You may be prompted to authenticate as the following actions require root.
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
        echo Device not detected. Did you enter the correct port name?
        exit 2
    fi
}

program() {
    echo Note: You may be prompted to authenticate as the following actions require root.
    echo Connecting to /dev/$port...
    {
        sudo stty -F "/dev/$port" 115200 cs8 -cstopb -parenb raw -echo
    } || {
        echo Connection to /dev/$port failed.
        exit 2
    }
    echo Sending contents of $1...
    cat $1 > /dev/$port
    echo Sending complete.
}

serial() {
    echo Note: You may be prompted to authenticate as the following actions require root.
    echo Connecting to /dev/$port...
    {
        sudo stty -F "/dev/$port" 115200 cs8 -cstopb -parenb raw -echo
    } || {
        echo Connection to /dev/$port failed.
        exit 2
    }
    echo Macro Microcontroller Kit Serial Terminal. Press ^C to close this terminal.
    while true; do
        read -p "/dev/$port> " text
        echo "$text" > /dev/$port
    done
}

validate() {
    if [[ -f "$1" ]]; then
        lineno=0
        sourceflag=0
        statementlist=("PRINT" "LET" "INPUT" "GPIO" "LSVAR" "END" "EXIT" "KEY" "REM" "")
        operationlist="="
        variablelist=("LED1" "LED2" "LED3" "IO1" "IO2" "IO3" "BELL" "MOTOR")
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
                echo File "$1": Line $lineno: Invalid statement -\> "$line"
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
                echo File "$1": Line $lineno: Invalid variable for GPIO statement -\> "$line"
            fi
        done < "$1"
        if [[ $sourceflag -eq 0 ]]; then
            echo File "$1": No errors were found.
        fi
    else
        echo File not found. Did you enter the correct file path?
        exit 2
    fi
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

echo Macro Microcontroller Kit Version 0.0.2. Copyright \(C\) 2026 Nicholas Lim.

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
                    echo Invalid argument. Run "help" for a list of valid ones.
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
            echo Missing argument. Run "help" for a list of valid ones.
            exit 1
        fi
        ;;
    help | "")
        cat << EOF
A CLI script for programming and managing Macro Microcontroller 2 boards.

Usage: ~/macro-microcontroller-kit.sh [options] [commands] [arguments]

Commands:
help        Show available options, commands and arguments.
install     Download and install the firmware onto a device.
            Usage: ~/macro-microcontroller-kit.sh install -p <port> -f <firmware>
docs        Open the Macro Microcontroller 2 Documentation in your browser.
create      Create a new or overwrite existing Macro Microcontroller BASIC file.
            Usage: ~/macro-microcontroller-kit.sh create -c <file> -m [mode]
program     Upload a Macro Microcontroller BASIC program to a device.
            Usage: ~/macro-microcontroller-kit.sh program -p <port> -c <file>
serial      Start a serial terminal for communicating with a device.
            Usage: ~/macro-microcontroller-kit.sh serial -p <port>
validate    Validate a Macro Microcontroller BASIC program.
            Usage: ~/macro-microcontroller-kit.sh validate -c <file>

Options:
-v          Show version and copyright information.

Arguments:
-f          Firmware to install.
            Expected value: BASIC or DOS
-p          Device serial port without the "/dev/" prefix.
            Expected value: ttyS*, ttyACM* or ttyUSB*
-m          File creation mode. Defaults to empty.
            Expected value: empty or example
-c          Path to source code file.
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
                    echo Invalid argument. Run "help" for a list of valid ones.
                    exit 1
                    ;;
            esac
        done
        if [[ -n "$filename" && -n "$port" ]]; then
            program "$filename" "$port"
            exit 0
        else
            echo Missing argument. Run "help" for a list of valid ones.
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
                    echo Invalid argument. Run "help" for a list of valid ones.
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
            echo Missing argument. Run "help" for a list of valid ones.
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
                    echo Invalid argument. Run "help" for a list of valid ones.
                    exit 1
                    ;;
            esac
        done
        if [[ -n "$port" ]]; then
            serial "$port"
            exit 0
        else
            echo Missing argument. Run "help" for a list of valid ones.
            exit 1
        fi
        ;;
    validate)
        while getopts "c:" file; do
            case "$file" in
                c)
                    filename="$OPTARG"
                    ;;
                *)
                    echo Invalid argument. Run "help" for a list of valid ones.
                    exit 1
                    ;;
            esac
        done
        if [[ -n "$filename" ]]; then
            validate "$filename"
            exit 0
        else
            echo Missing argument. Run "help" for a list of valid ones.
            exit 1
        fi
        ;;
    docs)
        echo Launching Macro Microcontroller 2 Documentation in your browser...
        python -m webbrowser https://nicholas1023.github.io/macro-microcontroller-2
        ;;
    -v)
        exit 0
        ;;
    *)
        echo Invalid command. Run "help" for a list of valid ones.
        exit 1
        ;;
esac