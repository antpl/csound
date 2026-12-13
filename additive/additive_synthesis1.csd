;; additive_synthesis1.csd — generative additive synthesis with a sweeping resonant filter
;; Author: Luis Antunes Pena
;; License: This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](LICENSE) for the full terms.
;;
;; Description:
;;   A long-running generative texture (the score lasts 10 hours).
;;   instr 1   starts up to 10 partials per second (8–32 at the same time).
;;             Their start frequencies follow a rising sweep from 55 Hz up to
;;             880–1760 Hz that repeats 1.1 times per second.
;;   instr 10  one partial: a slow glide of up to ±1 semitone, a random
;;             duration, envelope and stereo position, plus a global tremolo.
;;   instr 11  takes the summed output (monitor), adds a band-pass filtered copy
;;             whose centre frequency sweeps 55–5000 Hz every 10 seconds.
;;   instr 999 takes everything so far (monitor) and adds a reverb.
;;
;; Run: csound additive_synthesis1.csd   (real-time output to the default audio device)
;;      Stop with Ctrl-C.

<CsoundSynthesizer>
<CsOptions>
-odac -A -m0 -d -3  -+msg_color=0
</CsOptions>
<CsInstruments>

sr     = 44100
ksmps  = 32
nchnls = 2
0dbfs  = 1

seed 0             ; seed random generators from the system clock: every run is different

; oscillator waveform: fundamental plus partials 2, 3 and 4 (GEN10)
iftsize = 2^14
gisine  = ftgen(0, 0, iftsize, 10, 1, 0.33, .5, .1333)

;-----------------------------------------------------------
; instr 1: control — triggers partials, global filter and tremolo
;-----------------------------------------------------------
instr 1

  iftsize = ftlen(gisine)
  print iftsize

  ; trigger: 10 events per second
  ; (alternative: trigger when a random signal crosses 0.5)
  ; krnd  = randomi:k(0, 1, 5)
  ; ktrig = trigger(krnd, .5, 2)
  ktrig = metro(10)
  isdur = 25                         ; maximum duration of a partial in seconds

  ; start frequency: a rising sweep from ifmin to kfmax, 1.1 times per second
  kfreq = phasor:k(1.1)
  ifmin = 110 * .5
  kfff  = randomh:k(1, 2, .5)
  kfmax = 880 * kfff                 ; top of the sweep: 880–1760 Hz
  kfreq = kfreq * (kfmax - ifmin) + ifmin
  gkfreq = kfreq                     ; global: read by instr 10 at note start

  ; maximum number of partials sounding at once: 8–32
  kkmax = randomh:k(1, 4, .5)
  kmax  = 8 * kkmax
  schedkwhen ktrig, 0, kmax, 10, 0, isdur

  ; global filter: centre frequency sweeps 55–5000 Hz (10 s period)
  kffreq  = oscil:k(1, .1)
  iffmin  = 55
  iffmax  = 5000
  gkffreq = (kffreq * .5 + .5) * (iffmax - iffmin) + iffmin

  ; global tremolo: 10 Hz, random depth
  kamptr = randomi:k(.133, .5, .1)
  ktrem  = oscil:k(kamptr, 10)
  gktrem = (log(ktrem + 1)) / 2 + 1

endin

;-----------------------------------------------------------
; instr 10: one partial
;   p3 = maximum duration (the actual duration is random)
;-----------------------------------------------------------
instr 10

  ; glide from the current sweep frequency to up to ±1 semitone away
  ifreq1 = i(gkfreq)
  ihalft = 1
  ipowf1 = 2^(ihalft/12)
  ipowf2 = 2^(-ihalft/12)
  idev   = random(ipowf2, ipowf1)
  ifreq2 = ifreq1 * idev

  ; random duration between p3/2 and p3
  idur = random(p3/2, p3)
  p3   = idur

  kfreq = expon:k(ifreq1, p3, ifreq2)

  ; amplitude with global tremolo
  iamp = random(0.008, .04)
  kamp = iamp * gktrem

  ; (placeholder for a frequency-dependent amplitude, see additive_synthesis2.csd)
  iampf = 0

  asine = poscil:a(kamp, kfreq, gisine)

  ; random fixed stereo position
  ipan = random(0, 1)

  ; envelope: random attack and decay, sustain fills the rest
  iatt  = random(0.1, p3/4)
  idec  = random(0.5, p3*3/4)
  isus  = idur - iatt - idec
  inull = 0.0001
  aenv  = expseg:a(inull, iatt, 1, isus, 1, idec, inull)

  aout1 = asine * ipan       * aenv
  aout2 = asine * (1 - ipan) * aenv
  out(aout1, aout2)

  prints "\n sine %.2f - %.2f Hz \t %.2f s \t(<%.2f %.2f %.2f>) - iampf = %.2f", ifreq1, ifreq2, idur, iatt, isus, idec, iampf

endin

;-----------------------------------------------------------
; instr 11: resonant filter on the summed output of instr 10
;-----------------------------------------------------------
instr 11

  ain1, ain2 monitor                 ; everything output so far in this cycle
  kfreq = gkffreq
  kbw   = 3 * kfreq / 2
  ares1 = reson(ain1, kfreq, kbw)
  ares2 = reson(ain2, kfreq, kbw)
  abal1 = balance(ares1, ain1)       ; restore the loudness after filtering
  abal2 = balance(ares2, ain2)
  iamp  = 2
  aout1 = abal1 * iamp
  aout2 = abal2 * iamp
  out(aout1, aout2)                  ; added on top of the dry signal

endin

;-----------------------------------------------------------
; instr 999: reverb on everything (dry + filtered)
;-----------------------------------------------------------
instr 999

  ain1, ain2 monitor
  arev1, arev2 reverbsc ain1, ain2, 0.85, 4000
  kamp  = randomi:k(0.5, 1, .1)      ; slowly changing reverb level
  aout1 = arev1 * kamp
  aout2 = arev2 * kamp
  out(aout1, aout2)

endin

</CsInstruments>
<CsScore>
#define DUR #36000#                  ; 10 hours
i1    0  $DUR
i11   0  $DUR
i999  0  $DUR
e
</CsScore>
</CsoundSynthesizer>
