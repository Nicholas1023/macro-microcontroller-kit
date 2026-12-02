# Macro Microcontroller Kit

<img src="screenshot.png" width="50%" height="50%">

A command-line interface script for managing <a href="https://github.com/Nicholas1023/macro-microcontroller-2">Macro Microcontroller 2</a> devices. It provides utilities such as a basic serial terminal for communication, a firmware installer which downloads and flashes Macro Microcontroller BASIC and DOS releases from my <a href="https://github.com/Nicholas1023/macro-microcontroller-2">Macro Microcontroller 2 repository</a> and a program validator for my custom version of BASIC.

Usage: <code>~/macro-microcontroller-kit.sh [options] [commands] [arguments]</code>

## Installation
To install my script, run the following command in your terminal to start the installer:
```sh
curl -fsSL https://raw.githubusercontent.com/Nicholas1023/macro-microcontroller-kit/main/install.sh | bash
```

## Commands
- <code>help</code>: Show available options, commands and arguments.
- <code>install</code>: Download and install the firmware onto a device. Usage: <code>~/macro-microcontroller-kit.sh install -p &lt;port&gt; -f &lt;firmware&gt;</code>
- <code>docs</code>: Open the Macro Microcontroller 2 Documentation in your browser.
- <code>create</code>: Create a new or overwrite existing Macro Microcontroller BASIC file. Usage: <code>~/macro-microcontroller-kit.sh create -c &lt;file&gt; -m &lt;mode&gt;</code>
- <code>program</code>: Upload a Macro Microcontroller BASIC program to a device. Usage: <code>~/macro-microcontroller-kit.sh program -p &lt;port&gt; -c &lt;file&gt;</code>
- <code>serial</code>: Start a serial terminal for communicating with a device. Usage: <code>~/macro-microcontroller-kit.sh serial -p &lt;port&gt;</code>
- <code>validate</code>: Validate a Macro Microcontroller BASIC program. Usage: <code>~/macro-microcontroller-kit.sh validate -c &lt;file&gt;</code>

## Options
- <code>-v</code>: Show version and copyright information.

## Arguments
- <code>-f</code>: Firmware to install. Expected value: <code>BASIC</code> or <code>DOS</code>
- <code>-p</code>: Device serial port without the "<code>/dev/</code>" prefix. Expected value: <code>ttyS*</code>, <code>ttyACM*</code> or <code>ttyUSB*</code>
- <code>-m</code>: File creation mode. Defaults to <code>empty</code>. Expected value: <code>empty</code> or <code>example</code>
- <code>-c</code>: Path to source code file.

## Requirements
This script is intended for Macro Microcontroller 2 boards and requires bash to run. However, other microcontroller boards may also be compatible, depending on the command used:
- <code>help</code>, <code>docs</code>, <code>create</code>, <code>validate</code>: Microcontroller board not required.
- <code>install</code>: Works on most RP2040-based boards.
- <code>serial</code>: Works on boards with serial communication at 115200 baud.
- <code>program</code>: Works on boards with Macro Microcontroller BASIC/DOS installed.