# ASIC

- [Read the documentation for project](docs/info.md)

## What is this?

my asic is a pretty simple heartbeat generator with a pulse pattern detector. it generates repeating 8-slot pulse sequences, with 00 being around 60 bpm, 01 being around 120 bpm, etc. the pulse pattern detector shifts the active pulse stream through a 6-bit shift register on every time slot and compares it against the 6-bit target pattern set. there's an interval analyzer as well, and that counts active pulses inside the 6-slot shift window.

this was my first time ever working with anything like this, and i've learned so much over the past week.

please let me know if you find any errors or have any suggestions! i'd love to hear them :)
# images
<img width="939" height="461" alt="Screenshot 2026-12-01 at 11 43 54 PM" src="https://github.com/user-attachments/assets/a4208272-864c-4faf-8a79-cf976e267053" />
<img width="1426" height="378" alt="Screenshot 2026-12-01 at 11 44 24 PM" src="https://github.com/user-attachments/assets/eba67c58-7e8e-42e4-bb97-cacae525e774" />

### made by diya panthulu 2026 :D
