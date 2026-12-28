# Macro Microcontroller Kit

<img src="screenshot.png" width="50%" height="50%">

A command-line interface script for programming and managing <a href="https://github.com/Nicholas1023/macro-microcontroller-2">Macro Microcontroller 2</a> boards. It provides utilities such as a basic serial terminal for communication, a firmware installer which downloads and flashes Macro Microcontroller BASIC and DOS releases from my <a href="https://github.com/Nicholas1023/macro-microcontroller-2">Macro Microcontroller 2 repository</a> and a program validator for my custom version of BASIC. I made this to simplify my programming workflow for my microcontroller board, as it runs on a custom BASIC intepreter I made.

Demo video for installer and a few commands: <a href="https://nicholas1023.github.io/assets/macro-microcontroller-kit-demo.mp4">https://nicholas1023.github.io/assets/macro-microcontroller-kit-demo.mp4</a>

Usage: <code>macro-microcontroller-kit.sh [commands] [arguments]</code>

## Installation
To install the stable release, run the following command in your terminal to start the installer:
```sh
curl -fsSL https://github.com/Nicholas1023/macro-microcontroller-kit/releases/download/v0.0.5/macro-microcontroller-kit-v0.0.5-installer.sh | bash
```

## Commands
- <code>basic</code>: Start an interactive Macro Microcontroller BASIC shell.
- <code>create</code>: Create a new or overwrite an existing Macro Microcontroller BASIC file.<br>Usage: <code>macro-microcontroller-kit.sh create -c &lt;file&gt; -m [mode]</code>
- <code>docs</code>: Open the Macro Microcontroller 2 Documentation in your browser.
- <code>help</code>: Show available commands and arguments.
- <code>install</code>: Download and install the firmware onto a device.<br>Usage: <code>macro-microcontroller-kit.sh install -p &lt;port&gt; -f &lt;firmware&gt;</code>
- <code>program</code>: Upload a Macro Microcontroller BASIC program to a device.<br>Usage: <code>macro-microcontroller-kit.sh program -p &lt;port&gt; -c &lt;file&gt;</code>
- <code>serial</code>: Start a serial terminal for communicating with a device.<br>Usage: <code>macro-microcontroller-kit.sh serial -p &lt;port&gt;</code>
- <code>uninstall</code>: Uninstall Macro Microcontroller Kit.
- <code>update</code>: Update Macro Microcontroller Kit installation.
- <code>validate</code>: Validate a Macro Microcontroller BASIC program.<br>Usage: <code>macro-microcontroller-kit.sh validate -c &lt;file&gt;</code>
- <code>version</code>: Show version and copyright information.

## Arguments
- <code>-c</code>: Path to source code file.
- <code>-f</code>: Firmware to install.<br>Expected value: <code>BASIC</code> or <code>DOS</code>
- <code>-m</code>: File creation mode. Defaults to <code>empty</code>.<br>Expected value: <code>empty</code> or <code>example</code>
- <code>-p</code>: Device serial port without the <code>/dev/</code> prefix.<br>Expected value: <code>ttyS*</code>, <code>ttyACM*</code> or <code>ttyUSB*</code>

## Requirements
This script is intended for Macro Microcontroller 2 boards and requires bash to run. However, other microcontroller boards may also be compatible, depending on the command used:
- <code>basic</code>, <code>create</code>, <code>docs</code>, <code>help</code>, <code>uninstall</code>, <code>update</code> and <code>validate</code>: Microcontroller board not required.
- <code>install</code>: Works on most RP2040-based boards.
- <code>serial</code>: Works on boards with serial communication at 115200 baud.
- <code>program</code>: Works on boards with Macro Microcontroller BASIC/DOS installed.

The following commands require an internet connection:
<code>create -m example</code>, <code>docs</code>, <code>install</code> and <code>update</code>