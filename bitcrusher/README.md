# bitcrusher

A bit crusher for sound files, with feedback you control live from the keyboard, randomly moving resonant low-pass filters, feedback delays and reverb.

## How it works

```
sound file -> mono sum (+ feedback from the output)
           -> soft clip -> bit reduction
           -> 2 x moogladder low-pass (left / right)
           -> 2 x feedback delay
           -> output
filters + delays -> reverb send (randomly moving balance) -> reverbsc
```

1. **instr bitcrusher** loops a sound file, mixes it to mono and adds feedback from its own output. It then soft-clips the signal, reduces the bit depth, and filters it with two resonant `moogladder` low-pass filters whose cutoff and resonance move randomly. Two feedback delays follow.
2. **instr reverb** reverberates the send buses.

## Keyboard control

Type into the terminal running Csound:

| Key | Feedback |
|---|---|
| `0` | off |
| `1`–`8` | 0.1–0.8 |
| `9` | 0.9 |

## Setup

1. The sound file isn't included. In **instr bitcrusher**, set `smp` to a sound file of your own. It can be mono, stereo or multichannel:
   ```csound
   smp:S = "/path/to/your/sound.wav"
   ```
2. Run it from a terminal, so the key presses reach Csound:
   ```
   csound bitcrusher.csd
   ```

The piece plays for 100 seconds.

## Requirements

- [Csound](https://csound.com/) 7 (the file uses Csound 7 syntax: named instruments, typed variables)
- A sound file

## License

This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](../LICENSE) for the full terms.
