# Feedback network inspired by Jaap Vink

A self-oscillating feedback network inspired by the work of the Dutch electronic music pioneer Jaap Vink. There is no input sound: a random DC offset starts the loop, and it keeps itself going without ever repeating.

> **Warning:** this is a feedback patch. Start with a low monitoring level.

## How it works

```
   ┌──> delay -> ring modulator -> reverb -> 8 parametric EQs ──┐
   │                                (slowly drifting freqs)     │
   └──────── envelope-follower ducking <────────────────────────┘
                                   │
                                   └──> soft clip -> output
```

1. **Delay:** a short delay (10 ms) feeds the loop.
2. **Ring modulator:** multiplies the signal with a sine wave.
3. **Reverb:** `reverbsc`, mixed with the dry ring-modulated signal in a slowly changing balance.
4. **Equalizers:** eight `pareq` filters, spread from about 30 Hz to 5 kHz. Their frequencies and Q drift slowly and randomly, so the spectrum of the loop keeps changing.
5. **Ducking:** an envelope follower turns the signal down when it gets loud, which keeps the loop from running away.
6. The result goes back into the delay, and to the output through a soft clipper below 0 dBFS.

## The files

| File | Description |
|---|---|
| `jaapvink1_csd7.csd` | The basic network; the ring modulator runs at a fixed 7 Hz. Runs without any interaction. |
| `jaapvink1_csd7_v02.csd` | The same network with keyboard control of the ring modulator and recording to a file. |

### Keyboard control (`jaapvink1_csd7_v02.csd`)

Type into the terminal running Csound:

| Key | Action |
|---|---|
| `1`–`9` | pick a random ring-modulator frequency from a range: `1` = 0.1–0.9 Hz, `2` = 1–10 Hz … `9` = 1000–3000 Hz |
| `r` | start recording the output to `rec_<date>.aiff`, in the folder where Csound was started |
| `s` | stop recording |

## Run

```
csound jaapvink1_csd7.csd
```

Both files run until you stop them with `Ctrl-C`.

## Requirements

- [Csound](https://csound.com/) 7 (the files use Csound 7 syntax)

## License

This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](../LICENSE) for the full terms.
