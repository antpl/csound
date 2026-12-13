;; additive_synthesis4.csd — additive chord from a harmonic series, with three reverbs
;; Author: Luis Antunes Pena
;; License: This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](LICENSE) for the full terms.
;;
;; Description:
;;   instr 10  builds one chord from harmonics 6, 7, 8 ... of a fundamental
;;             (3 to p6 partials). Each partial gets a random duration and is
;;             panned alternately left and right.
;;   instr 100 one sine partial: swell up and down, and a glide up by a
;;             semitone (16/15) in the second half.
;;   instr 99  three reverbs with different room sizes; each partial is sent
;;             to them with different levels.
;;   instr 1   (not used in the score) repeats chords at a random rate —
;;             see the commented example at the end of the score.
;;
;; Run: csound additive_synthesis4.csd   (real-time output to the default audio device)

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

; reverb sends: three stereo pairs, one per reverb
garev1 init 0
garev2 init 0
garev3 init 0
garev4 init 0
garev5 init 0
garev6 init 0

;-----------------------------------------------------------
; instr 1: repeats chords (instr 10) at a random rate
;   p4 = amplitude, p5 = fundamental (Hz), p6 = max number of partials,
;   p7 = harmonic offset (passed on, not used yet),
;   p8/p9 = min/max chords per second, p10/p11 = min/max chord duration (s)
;-----------------------------------------------------------
instr 1

  iamp        = p4
  ifreq       = p5
  innotes     = p6
  iharmoffset = p7
  kfreq = randomi:k(p8, p9, 1)
  km    = metro(kfreq)
  kdur  = randomi:k(p10, p11, 2)
  schedkwhen km, 0, 0, 10, 0, kdur, iamp, ifreq, innotes, iharmoffset

endin

;-----------------------------------------------------------
; instr 10: one chord
;   p4 = amplitude of each partial, p5 = fundamental (Hz),
;   p6 = maximum number of partials (the actual number is random, from 3)
;-----------------------------------------------------------
instr 10

  prints "\n"
  if1  = p5
  iamp = p4

  indx init 0
  incr = 1
  imax = random(3, p6)

  chords:
    istart = 0
    idur   = p3 * random(0.5, 2)       ; each partial lasts 0.5–2 × p3
    iamp   = p4 * random(0.9, 1)
    ifreq  = if1 * (indx + 6)          ; harmonics 6, 7, 8 ...
    ipan   = indx % 2                  ; alternately hard left / hard right
    isend1 = indx % 3 * 0.3            ; send to reverb 1: 0, 0.3 or 0.6
    isend2 = random(0.2, 0.6)          ; send to reverb 2
    isend3 = random(0.4, 0.8)          ; send to reverb 3
    ienv   = 0.5                       ; peak in the middle; try random(0.1, 0.9)
    schedule 100, istart, idur, iamp, ifreq, ienv, ipan, isend1, isend2, isend3
  loop_le indx, incr, imax, chords

endin

;-----------------------------------------------------------
; instr 100: one sine partial
;   p4 = amplitude, p5 = frequency (Hz), p6 = position of the peak (0–1),
;   p7 = pan (0–1), p8/p9/p10 = sends to reverbs 1/2/3
;-----------------------------------------------------------
instr 100

  iamp = p4
  ienv = p6
  iatt = p3 * ienv
  idec = p3 * (1 - ienv)
  aamp = expseg:a(0.00001, iatt, iamp, idec, 0.000001)

  ; hold the pitch, then glide up a semitone (16/15)
  ifreq = p5
  ifn   = 1
  kfreq = expseg:k(ifreq, p3*.5, ifreq, p3*.5, ifreq*16/15)
  asig  = poscil:a(1, kfreq, ifn)

  ipan = p7
  a1, a2 pan2 asig*aamp, ipan

  out(a1, a2)

  ; send to the three reverbs
  isend1 = p8
  isend2 = p9
  isend3 = p10
  garev1 += isend1 * a1
  garev2 += isend1 * a2
  garev3 += isend2 * a1
  garev4 += isend2 * a2
  garev5 += isend3 * a1
  garev6 += isend3 * a2

  print iamp, ifreq, ienv, p3, iatt, idec, ipan, isend1, isend2, isend3

endin

;-----------------------------------------------------------
; instr 99: three stereo reverbs (large, medium, small room)
;-----------------------------------------------------------
instr 99

  iroom1 = 0.85
  iroom2 = 0.65
  iroom3 = 0.5
  ihfd   = sr/8                        ; high-frequency damping cutoff
  arev1, arev2 reverbsc garev1, garev2, iroom1, ihfd
  arev3, arev4 reverbsc garev3, garev4, iroom2, ihfd
  arev5, arev6 reverbsc garev5, garev6, iroom3, ihfd
  arevl = sum(arev1, arev3, arev5)
  arevr = sum(arev2, arev4, arev6)
  out(arevl, arevr)
  clear garev1, garev2, garev3, garev4, garev5, garev6

endin

</CsInstruments>
<CsScore>
f1 0 8192 10 1                         ; sine wave
;;    start dur  p4    p5    p6
;;               amp   freq  max nr of partials
i10   0     5    0.06  20    100
i99   0     14                         ; reverb: longer than the longest partial (10 s) plus a tail

;; example for instr 1 (repeated chords):
;;   p4   p5  p6  p7  p8   p9   p10 p11
;; i1 0 30 0.06 20  30  0   0.2  0.5  3   8
e
</CsScore>
</CsoundSynthesizer>
