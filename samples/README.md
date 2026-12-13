# samp2buffer

A Csound instrument that loads an audio sample into a buffer table and plays it back through an oscillator.

## How it works

1. **Instr 1** loads a sample from disk and loops it. Press any key to capture a segment into a buffer table.
2. **Instr 2** writes the current audio into the table.
3. **Instr 3** plays the table back via an oscillator.
4. **Instr 99** adds reverb to the output.

Each keypress captures a new snippet and triggers a new playback event, allowing layered textures to build up over time.

## Setup

1. Set the `Sdir` and `Sample` variables in **instr 1** to point to your own audio file:
   ```csound
   Sample = "your_sample.wav"
   Sdir = "/path/to/your/samples/"
   ```
2. Run with Csound:
   ```
   csound samp2buffer.csd
   ```

## Requirements

- [Csound](https://csound.com/) (tested with Csound 6)
- An audio file (mono or stereo) to load

## License

This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](../LICENSE) for the full terms.
