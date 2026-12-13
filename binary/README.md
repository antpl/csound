# binrhythm

A rhythm generator that turns random numbers into binary patterns. Each bit of the number becomes one step of a rhythm: `1` plays a plucked sound, `0` is a rest, like a step sequencer.

## How it works

1. **Instr 1** is the clock. It triggers a new pattern 2.1 times per second (`ifm`).
2. **Instr 10** picks a random integer that fits in `ibits` bits (5 by default, so 0–31) and converts it to binary by repeatedly dividing by 2. The bits are stored in the array `gibin[]` and printed in the terminal, e.g. `19 in bin (5 bits): 1 0 0 1 1`.
3. **Instr 100** divides one clock period into `ibits` equal steps and schedules one event per bit.
4. **Instr 101** plays a plucked sound (`pluck`) for every `1`, with random pitch, timbre, amplitude and stereo position. Low notes are sent to the reverb more strongly.
5. **Instr 999** adds reverb.

## Things to try

In **instr 1**:

```csound
ifm   = 2.1   ; patterns per second (tempo)
ibits = 5     ; number of bits = steps per pattern
```

Changing `ibits` changes the meter: 3 bits gives 3 steps, 7 bits gives 7 steps, and so on. Adjust `ifm` at the same time to keep a comfortable tempo.

In **instr 10**, limiting the range of the random number changes the kind of rhythm. For example, small numbers have their `1`s only in the low bits.

## Run

```
csound binrhythm.csd
```

The piece plays for 100 seconds.

## Requirements

- [Csound](https://csound.com/) 7

## License

This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](../LICENSE) for the full terms.
