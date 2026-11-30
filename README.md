# Macro Microcontroller Kit
A command-line interface for managing <a href="https://github.com/Nicholas1023/macro-microcontroller-2">Macro Microcontroller 2</a> devices. It provides utilities such as a basic serial terminal for communication and a firmware installer which downloads and flashes Macro Microcontroller BASIC and DOS releases from my <a href="https://github.com/Nicholas1023/macro-microcontroller-2">Macro Microcontroller 2 repository</a>.

Usage: <code>./macro-microcontroller-kit.sh [subcommand] [options]</code>

## Installation
To install my script, run the following command in your terminal to start the installer:
```sh
curl -fsSL https://raw.githubusercontent.com/Nicholas1023/macro-microcontroller-kit/main/install.sh | bash
```

## Commands
- help: Show a list of subcommands and options.
- install: Download and install the firmware to a device.
- docs: Open the Macro Microcontroller 2 Documentation in your browser.
- program: Open a source file in a text editor and send the program to a device.
- serial: Start a serial terminal to send data to a device.

## Options
- -v: Show version and copyright.
- -f: Firmware to install. (BASIC or DOS)
- -p: Device serial port.
- -c: Source code file path.

## Requirements
This script is intended for Macro Microcontroller 2 boards. However, other boards may also be compatible, depending on the command used:
- help, docs: Microcontroller board not required.
- install: Works on most RP2040-based boards.
- serial: Works on boards with serial communication at 115200 baud.
- program: Works on boards with Macro Microcontroller BASIC/DOS installed.
