# Utilities

Small helper opcodes and instruments that can be reused in other pieces.

## linesamplehold.csd

A user-defined opcode, `linesamphold`, that generates stepped control signals: a sample-and-hold applied to an LFO. A triangle or sawtooth LFO is sampled at a regular trigger rate, and the held value is scaled to a range. Depending on the ratio between the LFO and trigger rates, the result is a rising or falling scale, a pattern going up and down, or a slowly shifting sequence.

```csound
ksh linesamphold ktrigf, kmin, kmax, iwave, klfof
```

| Argument | Meaning |
|---|---|
| `ktrigf` | trigger frequency: how often a new value is sampled (Hz) |
| `kmin`, `kmax` | output range |
| `iwave` | LFO waveform: `1` = triangle, `4` = sawtooth |
| `klfof` | LFO frequency (Hz) |

The example instrument uses it as a pitch sequencer. A `vco` plays five notes per second between about 110 and 330 Hz. The lowest note drifts by up to a quarter-tone, and the LFO rate jumps between 1 and 4 Hz, so the pattern keeps changing.

### Run

```
csound linesamplehold.csd
```

The example plays for 100 seconds.

## Requirements

- [Csound](https://csound.com/)

## License

This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](../LICENSE) for the full terms.
