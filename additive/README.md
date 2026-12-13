# Additive Synthesis

Four Csound examples of additive synthesis: building complex sounds by adding many simple oscillators (partials) together.

These examples were built for **pedagogical purposes**. They were written for teaching sound synthesis, and each file adds one or two ideas to the previous one. They are meant to be read, run, changed and taken apart. Each file has comments explaining every instrument and parameter.

## The examples

| File | What it shows |
|---|---|
| `additive_synthesis1.csd` | Generative texture of gliding partials, a global tremolo, a sweeping resonant filter and reverb |
| `additive_synthesis2.csd` | Harmonic series from a table, a moving fundamental and frequency-dependent amplitude |
| `additive_synthesis3.csd` | Mostly inharmonic sine partials, alternative waveforms and a moving filtered layer |
| `additive_synthesis4.csd` | A single chord built from a harmonic series, sent to three reverbs |

### 1. `additive_synthesis1.csd`: generative partials

- **instr 1** starts up to 10 partials per second, with 8–32 sounding at once. Their start frequencies follow a rising sweep from 55 Hz to 880–1760 Hz.
- **instr 10** plays one partial. It glides by up to ±1 semitone and has a random duration, envelope and stereo position, plus a global tremolo.
- **instr 11** reads the summed output with `monitor` and adds a band-pass filtered copy whose centre frequency sweeps 55–5000 Hz.
- **instr 999** adds reverb to everything.

Concepts: event scheduling with `schedkwhen`, global control signals, random parameters, using `monitor` to process the summed output.

### 2. `additive_synthesis2.csd`: harmonic partials

This builds on example 1.

- 90 % of the partials step through a table of 16 harmonics, some of them slightly stretched, over a fundamental. After 64 partials the fundamental moves up or down by up to one octave, staying within 27.5–220 Hz.
- 10 % of the partials still come from the sweep.
- Higher partials are quieter. An empirical, frequency-dependent amplitude curve sets the level.
- The tremolo rate moves between 5 and 20 Hz.

Concepts: the harmonic series, reading frequency ratios from a table, harmonic vs. inharmonic spectra, balancing loudness across frequencies.

### 3. `additive_synthesis3.csd`: inharmonic partials

A variation of example 2 with the proportions reversed: 90 % inharmonic and 10 % harmonic partials.

- Uses pure sine waves. Square (`girect`) and triangle (`gitri`) tables are included so you can try other waveforms.
- The filtered layer (**instr 12**) has a random level and a moving stereo position.

Concepts: how the balance between harmonic and inharmonic partials changes the character of a texture, and how the waveform of each partial affects the sum.

### 4. `additive_synthesis4.csd`: a chord from the harmonic series

A short, non-generative example.

- **instr 10** builds one chord from harmonics 6, 7, 8 … of a 20 Hz fundamental, using 3 to 100 partials.
- **instr 100** plays one sine partial that swells up and down and glides up a semitone (16/15) in its second half. Partials are panned alternately left and right.
- **instr 99** runs three reverbs with different room sizes. Each partial is sent to them at different levels.
- **instr 1** isn't used in the score. It repeats chords at a random rate, and the score has a commented example of how to call it.

Concepts: loops at init time (`loop_le`), spectral chords, reverb sends with several global buses.

## How to run

```
csound additive_synthesis1.csd
```

All examples play in real time to the default audio device and need no setup.

- **Examples 1–3** are long-running generative pieces: the score lasts 10 hours. Stop them with `Ctrl-C`, or shorten them by changing `#define DUR #36000#` in the score (the value is in seconds).
- **Example 4** plays one chord and stops after about 14 seconds.

To render to a sound file instead of playing live, replace `-odac` in `<CsOptions>` with `-o output.wav`.

Every run sounds different, because `seed 0` seeds the random generators from the system clock.

## Ideas for experiments

- Change the number of simultaneous partials (`kmax`) or the trigger rate (`metro`).
- In examples 2 and 3, change the ratio of harmonic to inharmonic partials (`iih`), or edit the harmonics table `giftharm`.
- In example 3, replace `gisine` with `gitri` or `girect` in `poscil`.
- In example 4, try `ienv = random(0.1, 0.9)` for different envelopes per partial, or change the fundamental and the number of partials in the score.

## Requirements

- [Csound](https://csound.com/) 7. The files use Csound 7 syntax.

## License

Luís Antunes Pena. This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](../LICENSE) for the full terms.
