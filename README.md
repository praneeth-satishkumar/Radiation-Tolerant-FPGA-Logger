# ☢️ Radiation-Tolerant FPGA Logger (Simulation Only)

This project simulates a radiation event logging system using an FPGA. It uses Verilog-based logic to detect pulses from a simulated radiation sensor, logs timestamped event counts to EEPROM over I²C, and transmits the data via UART for monitoring.

> ✅ This version is a **simulation-only submission**. No hardware testing was conducted.

## 🧠 System Overview

The system monitors radiation-like pulses (simulated), logs each 1-second window's count alongside a timestamp to EEPROM, and transmits these log entries (4 bytes each) to a PC via UART.

### 🔧 Functional Modules:
- **Pulse Detector**: Identifies rising edges of `rad_event_in`
- **Timestamp Counter**: Tracks time since boot (1-second tick)
- **EEPROM Controller**: Stores 16-bit timestamp + 16-bit event count (24LC256)
- **UART Transmitter**: Sends log entries back to host
- **Verilog FSMs**: Control all operations

## 📦 Simulation-Only Features

| Feature                  | Included |
|--------------------------|----------|
| Radiation pulse simulation | ✅      |
| 1-second timer             | ✅      |
| I²C EEPROM write FSM       | ✅      |
| UART output of data        | ✅      |
| PCB Schematic & Layout     | ✅ (KiCad) |
| Real Geiger hardware       | ❌      |

## 🗂 Project Structure

```plaintext
├── src/                  # Verilog source files
│   ├── top.v
│   ├── logger.v
│   ├── eeprom_interface.v
│   ├── i2c_master.v
│   ├── event_counter.v
│   ├── timestamp_counter.v
│   ├── uart_tx.v
│   ├── baudrate_gen.v
│   └── reset_button.v
├── sim/                  # Testbench (optional)
│   └── testbench.v
├── python/
│   └── uart_reader.py    # Receives UART data
├── pcb/                  # Hardware design files
│   ├── Radiation Logger PCB Design.png
│   └── Radiation Logger PCB Schematic.png
├── docs/
│   └── Block Diagram.png
├── README.md
└── .gitignore
```

## 🧩 System Architecture
![Block Diagram](docs/Block-Diagram.png)

## 🛠 PCB Schematic and Layout (KiCad)
Although this submission is simulation-only, a complete PCB design has been created for future fabrication.

## 🧷 Full Schematic
![Schematic](pcb/Radiation-Logger-PCB-Schematic.png)

## 🖨 4-Layer PCB Layout
![PCB Layout](pcb/Radiation-Logger-PCB-Design.png)

## 🧪 Simulation Instructions
Open in Vivado, ModelSim, or your preferred simulator.

Use testbench.v to simulate:

Radiation pulses

EEPROM logging via I²C

UART transmission of logs

Optional: View output using waveform viewer or Python UART script.

## 📡 UART Data Format
Each entry sent over UART is 4 bytes:

Byte	Meaning
1	Timestamp high byte
2	Timestamp low byte
3	Count high byte
4	Count low byte

## 💻 UART Python Reader
```python
import serial, struct

ser = serial.Serial("COM4", 9600, timeout=1)

while True:
    if ser.in_waiting >= 4:
        raw = ser.read(4)
        ts, count = struct.unpack(">HH", raw)
        print(f"Timestamp: {ts}, Count: {count}")
Requires: pip install pyserial
```
## 📋 Deliverables Summary
Component	Status
Verilog modules	✅ Complete
Testbench simulation	✅ Provided
PCB design (KiCad)	✅ Done
Python UART script	✅ Included
Hardware test	❌ Not done

## 📜 License
This project is released under the MIT License.

## 🙋‍♂️ Author
Praneeth Satishkumar
Electrical Engineering | NC State
---

Let me know if you want:

- This README auto-linked with your testbench.v or GitHub repository
- Help generating a `.gitignore` or `.license` file
