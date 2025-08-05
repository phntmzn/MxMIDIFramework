# 🎹 MIFR CLI Tool Guide

The MIFR CLI tool provides a command-line interface to the MIFR MIDI framework, allowing you to interact with MIDI devices, send MIDI messages, create MIDI files, and monitor MIDI input from the terminal.

## 🚀 Installation

### Building from Source

```bash
# Clone the repository
git clone <repository-url>
cd mifr

# Build the CLI tool
swift build -c release

# The executable will be available at:
.build/release/mifr
```

### Making it Available System-wide

```bash
# Create a symbolic link to make it available as 'mifr'
sudo ln -s $(pwd)/.build/release/mifr /usr/local/bin/mifr

# Or add to your PATH
export PATH="$(pwd)/.build/release:$PATH"
```

## 📋 Available Commands

### `mifr help`
Show the help message with all available commands.

```bash
mifr help
```

### `mifr devices`
List all available MIDI devices, sources, and destinations on your system.

```bash
mifr devices
```

**Output Example:**
```
🎹 MIFR MIDI Device List
=======================

📱 MIDI Devices:
  1. IAC Driver
     Manufacturer: Apple Inc.
     Model: IAC Driver
     Online: ✅
     Entities: 1
       📡 Entity: Bus 1
         Sources: 1
         Destinations: 1

📡 MIDI Sources:
  1. IAC Driver Bus 1 (ID: 123456)

🎯 MIDI Destinations:
  1. IAC Driver Bus 1 (ID: 123456)
```

### `mifr monitor`
Monitor MIDI input in real-time. This will show all incoming MIDI messages.

```bash
mifr monitor
```

**Output Example:**
```
🎵 MIFR MIDI Monitor
===================
Press Ctrl+C to stop

📡 Connected to 1 MIDI source(s)

[0.123] #1 noteOn - Channel 1
   🎵 Note On: C4 (MIDI: 60, Freq: 261.6 Hz, Velocity: 64)
[0.456] #2 noteOff - Channel 1
   🔇 Note Off: C4 (MIDI: 60)
```

### `mifr send <destination> <command> [parameters...]`
Send MIDI messages to a specific destination.

#### Available Send Commands:

**Note Messages:**
```bash
# Send a note on
mifr send "IAC Driver Bus 1" note C4 64

# Send a note with duration (in seconds)
mifr send "IAC Driver Bus 1" note C4 64 2.0
```

**Control Change Messages:**
```bash
# Send control change (volume = 100)
mifr send "IAC Driver Bus 1" cc 7 100

# Send modulation wheel
mifr send "IAC Driver Bus 1" cc 1 64
```

**Program Change Messages:**
```bash
# Change to program 0 (Acoustic Grand Piano)
mifr send "IAC Driver Bus 1" pc 0

# Change to program 25 (Acoustic Guitar)
mifr send "IAC Driver Bus 1" pc 25
```

**Pitch Bend Messages:**
```bash
# Center position (no bend)
mifr send "IAC Driver Bus 1" bend 8192

# Maximum bend up
mifr send "IAC Driver Bus 1" bend 16383

# Maximum bend down
mifr send "IAC Driver Bus 1" bend 0
```

**System Messages:**
```bash
# Send timing clock
mifr send "IAC Driver Bus 1" clock

# Send start
mifr send "IAC Driver Bus 1" start

# Send stop
mifr send "IAC Driver Bus 1" stop
```

### `mifr create <output-file> <type> [parameters...]`
Create MIDI files with different content.

#### Available Create Types:

**Scale:**
```bash
# Create a C major scale
mifr create scale.mid scale
```

**Chord Progression:**
```bash
# Create a chord progression
mifr create chords.mid chord
```

**Custom Sequence:**
```bash
# Create a custom sequence with specific notes
mifr create custom.mid custom C4 D4 E4 F4 G4 A4 B4 C5

# Create a simple melody
mifr create melody.mid custom C4 E4 G4 C5 G4 E4 C4
```

### `mifr play <midi-file> <destination>`
Play a MIDI file to a specific destination.

```bash
# Play a MIDI file
mifr play scale.mid "IAC Driver Bus 1"

# Play a custom sequence
mifr play custom.mid "IAC Driver Bus 1"
```

## 🎵 Note Names

The CLI tool supports standard MIDI note names:

- **Natural notes:** C, D, E, F, G, A, B
- **Sharps:** C#, D#, F#, G#, A#
- **Flats:** Db, Eb, Gb, Ab, Bb
- **Octaves:** -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9

**Examples:**
- `C4` - Middle C
- `A4` - A above middle C (440 Hz)
- `C#5` - C sharp in the 5th octave
- `Bb3` - B flat in the 3rd octave

## 🎛️ Control Change Numbers

Common MIDI control change numbers:

| Number | Name | Description |
|--------|------|-------------|
| 0 | Bank Select | Select MIDI bank |
| 1 | Modulation Wheel | Modulation wheel |
| 7 | Channel Volume | Main volume |
| 10 | Pan | Stereo pan position |
| 11 | Expression Controller | Expression pedal |
| 64 | Damper Pedal | Sustain pedal |
| 65 | Portamento | Portamento on/off |
| 66 | Sostenuto | Sostenuto pedal |
| 67 | Soft Pedal | Soft pedal |

## 🎼 Program Numbers

Common MIDI program numbers (General MIDI):

| Number | Instrument | Number | Instrument |
|--------|------------|--------|------------|
| 0 | Acoustic Grand Piano | 64 | Soprano Sax |
| 1 | Bright Acoustic Piano | 65 | Alto Sax |
| 2 | Electric Grand Piano | 66 | Tenor Sax |
| 3 | Honky-tonk Piano | 67 | Baritone Sax |
| 4 | Electric Piano 1 | 68 | Oboe |
| 5 | Electric Piano 2 | 69 | English Horn |
| 6 | Harpsichord | 70 | Bassoon |
| 7 | Clavi | 71 | Clarinet |
| 24 | Acoustic Guitar (nylon) | 72 | Piccolo |
| 25 | Acoustic Guitar (steel) | 73 | Flute |
| 26 | Electric Guitar (jazz) | 74 | Recorder |
| 27 | Electric Guitar (clean) | 75 | Pan Flute |
| 28 | Electric Guitar (muted) | 76 | Blown Bottle |
| 29 | Overdriven Guitar | 77 | Shakuhachi |
| 30 | Distortion Guitar | 78 | Whistle |
| 31 | Guitar Harmonics | 79 | Ocarina |

## 🔧 Practical Examples

### 1. Setting up a Virtual MIDI Bus (macOS)

```bash
# Open Audio MIDI Setup
open -a "Audio MIDI Setup"

# Create an IAC Driver bus
# Then list devices to see it
mifr devices
```

### 2. Testing MIDI Communication

```bash
# In one terminal, start monitoring
mifr monitor

# In another terminal, send a note
mifr send "IAC Driver Bus 1" note C4 64
```

### 3. Creating a Simple Melody

```bash
# Create a C major scale
mifr create scale.mid scale

# Create a custom melody
mifr create melody.mid custom C4 E4 G4 C5 G4 E4 C4

# Play the melody
mifr play melody.mid "IAC Driver Bus 1"
```

### 4. Controlling a Synthesizer

```bash
# Set volume to 80%
mifr send "Your Synth" cc 7 102

# Change to piano sound
mifr send "Your Synth" pc 0

# Send a chord
mifr send "Your Synth" note C4 64
mifr send "Your Synth" note E4 64
mifr send "Your Synth" note G4 64
```

### 5. Creating a Drum Pattern

```bash
# Create a simple drum pattern (C4 = kick, D4 = snare, E4 = hi-hat)
mifr create drums.mid custom C4 D4 E4 C4 D4 E4 C4 D4
```

## 🐛 Troubleshooting

### No MIDI Devices Found
- Make sure you have MIDI devices connected
- On macOS, check Audio MIDI Setup
- Create a virtual MIDI bus for testing

### Destination Not Found
- Use `mifr devices` to see available destinations
- Make sure the destination name matches exactly (case-sensitive)
- Use quotes around destination names with spaces

### Permission Issues
- On macOS, grant microphone permissions if needed
- Make sure the CLI tool has access to Core MIDI

### MIDI File Issues
- Check that the output directory is writable
- Ensure the file extension is `.mid`
- Verify note names are valid

## 🔗 Integration with Other Tools

### Using with DAWs
```bash
# Send MIDI to Logic Pro
mifr send "Logic Pro" note C4 64

# Send MIDI to Ableton Live
mifr send "Live" cc 7 100
```

### Using with Virtual Instruments
```bash
# Send to Native Instruments Kontakt
mifr send "Kontakt" pc 0

# Send to Arturia V Collection
mifr send "Arturia" note C4 64
```

### Automation Scripts
```bash
#!/bin/bash
# Simple automation script
mifr send "IAC Driver Bus 1" cc 7 100
sleep 1
mifr send "IAC Driver Bus 1" note C4 64
sleep 2
mifr send "IAC Driver Bus 1" note C4 0
```

## 📚 Advanced Usage

### Batch Processing
```bash
# Create multiple scales
for note in C D E F G A B; do
    mifr create ${note}_scale.mid custom ${note}4 ${note}#4 ${note}5
done
```

### Real-time Performance
```bash
# Monitor and send simultaneously
mifr monitor &
MONITOR_PID=$!

# Send some notes
mifr send "IAC Driver Bus 1" note C4 64
sleep 1
mifr send "IAC Driver Bus 1" note C4 0

# Stop monitoring
kill $MONITOR_PID
```

The MIFR CLI tool provides a powerful and flexible way to interact with MIDI devices and create MIDI content from the command line. Whether you're testing MIDI setups, creating quick sequences, or automating MIDI workflows, the CLI tool makes it easy to work with MIDI from the terminal. 