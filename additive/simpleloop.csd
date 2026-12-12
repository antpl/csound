;; simpleloop.csd — looping additive synthesis
;; Author: Luis Antunes Pena
;; License: This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](LICENSE) for the full terms.
;;
;; Description:
;;   Every 5 seconds instr 1 builds a new cluster of 64 partials over a 55 Hz
;;   fundamental. Each partial is slightly detuned (±10 %), gets a random
;;   amplitude that falls off with partial number, a random stereo position,
;;   an accelerating tremolo and a random attack/decay envelope.
;;   All partials are sent to a stereo reverb (instr 99).
;;   Performance stops after 100 seconds (duration of instr 99 in the score).
;;
;; Run: csound simpleloop.csd   (real-time output to the default audio device)

<CsoundSynthesizer>
<CsOptions>
-odac -d -A -m0 -+msg_color=0
</CsOptions>
<CsInstruments>

sr     = 48000
ksmps  = 32
nchnls = 2
0dbfs  = 1.0
seed 0             ; seed random generators from the system clock: every run is different

garev1 init 0      ; global reverb send, left
garev2 init 0      ; global reverb send, right

;-----------------------------------------------------------
; instr 1: spawns one cluster of partials, then re-schedules itself
;   p3 = duration of each cluster (and time until the next one)
;-----------------------------------------------------------
instr 1

  indx  init 0
  imax  = 64       ; number of partials
  iadb  = -12      ; amplitude of the lowest partial in dB (falls to -48 dB at the top)
  ifund = 55       ; fundamental frequency in Hz

  while (indx < imax) do

    idev  = random(0.9, 1.1)                    ; detune each partial by up to ±10 %
    ifreq = (ifund + ifund * indx) * idev       ; harmonic series: 55, 110, 165 ... Hz
    iamp  = db(iadb + iadb * indx / imax) * random(0.1, 1)
    print iamp, ifreq
    schedule 2, 0, p3, iamp, ifreq              ; start one partial
    indx += 1

  od

  schedule 1, p3+.1, p3                            ; loop: next cluster after p3 seconds

endin

;-----------------------------------------------------------
; instr 2: one partial
;   p4 = amplitude, p5 = frequency in Hz
;-----------------------------------------------------------
instr 2

  iamp  = p4
  ifreq = p5

  ;calculate new duration
  p3 = random(p3*.8, p3*1.5)

  ; tremolo: its rate glides from 3–5 Hz up to 20 Hz over the note
  kamp = iamp * (0.5 + oscil(0.5, expon(round(random:i(3, 5)), p3, random:i(10, 50))))

  ; triangle-wave oscillator (table 2) at a random but fixed stereo position
  aout1, aout2 pan2 poscil(kamp, ifreq, 2), random:i(0, 1)

  ; envelope with a random peak position (10–80 % of the note)
  ienv  = random(0.2, 0.6)
  aenv  = linseg(0, p3 * ienv, 1, p3 * (1 - ienv), 0)
  aout1 = aenv * aout1
  aout2 = aenv * aout2
  out(aout1, aout2)

  ; send to reverb: each side gets its own changing send level
  garev1 += aout1 * expon(random(0.1, 0.3), p3, random(0.5, 2))
  garev2 += aout2 * expon(random(0.5, 0.8), p3, random(0.1, 0.3))

endin

;-----------------------------------------------------------
; instr 99: global stereo reverb
;-----------------------------------------------------------
instr 99

  arev1, arev2 reverbsc garev1, garev2, 0.85, sr/8
  out(arev1, arev2)
  clear garev1, garev2

endin

</CsInstruments>
<CsScore>
f2 0 2048 7 0 512 1 1024 -1 512 0   ; triangle wave (GEN07)
i1  0 5                              ; first cluster; instr 1 keeps re-scheduling itself every 5 s
i99 0 100                            ; reverb; the whole piece lasts 100 s
e
</CsScore>
</CsoundSynthesizer>
