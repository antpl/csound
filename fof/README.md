# fof_chaos

FOF (*fonction d'onde formantique*) synthesis driven by the logistic map, a simple equation that can behave chaotically. The output is a stream of vocal, vowel-like grains whose pitches follow the chaotic sequence.

## How it works

1. **Instr 1** iterates the logistic equation once per control cycle:

   ```
   x(n+1) = r · x(n) · (1 − x(n))
   ```

   The parameter `r` (`kdelta` in the code) wanders randomly between 3 and 4. In this range the equation moves between periodic and chaotic behaviour. Every time `x` changes, instr 1 triggers a new FOF note of random duration. It also prints the current value of `r`.
2. **Instr 10** plays one note with five `fof2` formant generators tuned to the vowel "a" (800, 1150, 2900, 3900 and 4950 Hz). The fundamental is `x` (between 0 and 1) times 1–3, 10 or 100. So the notes range from slow pulsing grains (below 3 Hz) to audible pitches (up to 100 Hz). Formant frequencies, bandwidths and amplitudes glide randomly by up to ±70 %, and the left and right channels get different formants and a moving stereo position.
3. **Instr 999** adds reverb.

## Run

```
csound fof_chaos.csd
```

The piece plays for 100 seconds. The terminal shows the current fundamental and the value of `r`.

## Learn more

- [`fof2` in the Csound manual](https://csound.com/manual/opcodes/fof2/)
- [Logistic map](https://en.wikipedia.org/wiki/Logistic_map)

## Requirements

- [Csound](https://csound.com/)

## License

This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](../LICENSE) for the full terms.
