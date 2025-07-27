import serial
import struct

PORT = "COM4"
BAUD_RATE = 9600
BYTES_PER_LOG = 4

ser = serial.Serial(PORT, BAUD_RATE, timeout=1)
print(f"[INFO] Listening on {PORT} at {BAUD_RATE} baud...\n")

try:
    while True:
        if ser.in_waiting >= BYTES_PER_LOG:
            raw_bytes = ser.read(BYTES_PER_LOG)
            timestamp, count = struct.unpack('>HH', raw_bytes)
            print(f"Timestamp: {timestamp:5} sec | Count: {count}")
except KeyboardInterrupt:
    print("\n[INFO] UART logging stopped.")
    ser.close()
