# Physical models

Instruments based on physical and semi-physical models: plucked strings, a prepared piano and vibraphone.

## The files

| File | Model | Description |
|---|---|---|
| `karplusstrong_mikelson.csd` | waveguide plucked string | A generative piece with accelerating repetitions and evolving timbre |
| `mel_vertical.csd` | `prepiano` (prepared piano) | Chords built from a melody, started and stopped from the keyboard |
| `vibes_example.csd` | `vibes` (vibraphone) | A four-minute piece of scales and patterns from a sample-and-hold structure |

### `karplusstrong_mikelson.csd`

A waveguide plucked-string instrument based on the plucked bass model by Hans Mikelson, from "Mathematical Modeling with Csound: From Waveguides to Chaos" in *The Csound Book* (MIT Press, 2000). A control instrument triggers plucked notes from a pitch set, with accelerating repetitions and a timbre that evolves over time. Control and note instruments keep triggering each other, so the piece continues until you stop it.

### `mel_vertical.csd`

A demonstration of the semi-physical model opcode `prepiano`. The notes of a melody are overlapped one after another, so the melody becomes a sequence of chords ("vertical"). The chords play either at one pulse or as two sequences at different rates. Occasionally some notes are sent to a string resonator (instr 60).

- **Press any key** in the terminal to start a new pattern or stop the current one.
- To use your own melody, change the MIDI notes in the table `gift` ("Table with stored midi notes").
- The terminal is cleared with the Unix command `clear`. On Windows, change it to `cls` or remove the `system_i` calls; this is only cosmetic.

### `vibes_example.csd`

A demonstration of the semi-physical model opcode `vibes`, about four minutes long. Its control structure works like a sample-and-hold circuit fed by a sawtooth wave, generating scales and patterns. Unlike the other two examples, the events are written in the score rather than triggered by other instruments. Each score line sets the amplitude, repetition rate, sweep time, frequency range, intervals and number of notes in a chord. You can also run it in more channels by changing `nchnls`.

## Setup

`vibes_example.csd` needs the strike sample `marmstk1.wav` in the same folder. It ships with Csound's examples, or you can [download it here](https://csound.com/docs/manual/examples/marmstk1.wav).

The other two files need no setup.

## Run

```
csound mel_vertical.csd
```

Run `mel_vertical.csd` from a terminal so the key presses reach Csound.

## Requirements

- [Csound](https://csound.com/)
- `marmstk1.wav` for `vibes_example.csd`

## License

This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](../LICENSE) for the full terms.

The waveguide model in `karplusstrong_mikelson.csd` is by Hans Mikelson.
