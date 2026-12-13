;; additive_synthesis3.csd — generative additive synthesis: mostly inharmonic sine partials
;; Author: Luis Antunes Pena
;; License: This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](LICENSE) for the full terms.
;;
;; Description:
;;   A long-running generative texture (the score lasts 10 hours), a variation
;;   of additive_synthesis2.csd.
;;   instr 1   starts up to 10 partials per second (8–40 at the same time).
;;   instr 10  one pure sine partial. 90 % are inharmonic, taken from a rising
;;             sweep (55 Hz to 440–1760 Hz); 10 % are harmonic, stepping through
;;             a table of 16 harmonics over a fundamental that moves by up to one
;;             octave every 64 partials (kept within 27.5–220 Hz).
;;   instr 12  outputs a band-pass filtered copy of the sum (55–5000 Hz sweep)
;;             with a random level and a moving stereo position.
;;   instr 999 adds a reverb to everything.
;;
;; Run: csound additive_synthesis3.csd   (real-time output to the default audio device)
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

; oscillator waveforms — instr 10 uses gisine; try gitri or girect instead
iftsize  = 2^14+1
iftsize2 = iftsize/2
gisine = ftgen(0, 0, iftsize, 10, 1)                                                    ; sine
girect = ftgen(0, 0, iftsize, -7, -1, 1, 1, iftsize2-1, 1, 1, -1, iftsize2-1, -1)       ; square
gitri  = ftgen(0, 0, iftsize, -7, -1, iftsize2, 1, iftsize2, -1)                        ; triangle

;-----------------------------------------------------------
; instr 1: control — triggers partials, global filter and tremolo
;-----------------------------------------------------------
instr 1

  gkftharm     init 0                ; index into the harmonics table
  gigroundfreq init 55               ; fundamental of the harmonic partials

  iftsize = ftlen(gisine)
  print iftsize

  ; harmonic ratios; 2, 4 and 8 are slightly stretched
  giftharm = ftgen(0, 0, 16, -2, 1, 2.09, 3, 3.9589, 5, 6, 7, 8.095678, 9, 10, 11, 12, 13, 14, 15, 16)

  ; trigger: 10 events per second
  ktrig = metro(10)
  isdur = 25                         ; maximum duration of a partial in seconds

  ; frequency of the inharmonic partials: rising sweep, once per second
  kfreq = phasor:k(1)
  ifmin = 110 * .5
  kfff  = randomh:k(.5, 2, .5)
  kfmax = 880 * kfff                 ; top of the sweep: 440–1760 Hz
  kfreq = kfreq * (kfmax - ifmin) + ifmin
  gkfreq = kfreq                     ; global: read by instr 10 at note start

  ; maximum number of partials sounding at once: 8–40
  kkmax = randomh:k(1, 5, .5)
  kmax  = 8 * round(kkmax)
  schedkwhen ktrig, 0, kmax, 10, 0, isdur

  ; global filter: centre frequency sweeps 55–5000 Hz (10 s period)
  kffreq  = oscil:k(1, .1)
  iffmin  = 55
  iffmax  = 5000
  gkffreq = (kffreq * .5 + .5) * (iffmax - iffmin) + iffmin

  ; global tremolo: random depth, rate moves between 5 and 20 Hz (20 s period)
  kamptr = randomi:k(.133, .5, .1)
  kfrtr  = oscil:k(1, .05)
  kfrtr  = (kfrtr * .5 + .5) * 15 + 5
  ktrem  = oscil:k(kamptr, kfrtr)
  gktrem = (log(ktrem + 1)) / 2 + 1

  ; deviation from harmonic frequencies (not used yet in instr 10)
  gkdev = randomi:k(0.9, 1.1, 0.5)

endin

;-----------------------------------------------------------
; instr 10: one partial
;   p3 = maximum duration (the actual duration is random)
;-----------------------------------------------------------
instr 10

  ; next ratio from the harmonics table (wraps around after 16)
  iindx   = i(gkftharm)
  imode   = 0                        ; raw index
  iwrap   = 1
  ifreqnr = table:i(iindx, giftharm, imode, 0, iwrap)

  ; 90 % inharmonic (from the sweep), 10 % harmonic (from the table)
  iih = random(0, 10)
  if iih < 9 then
    ifreq1 = i(gkfreq)
    prints "inharmonic"
  else
    ifreq1 = gigroundfreq * ifreqnr
    prints "harmonic"
  endif

  ifdev = i(gkdev)                   ; not used yet

  ; glide to up to ±1 semitone away
  ihalft = 1
  ipowf1 = 2^(ihalft/12)
  ipowf2 = 2^(-ihalft/12)
  idev   = random(ipowf2, ipowf1)
  ifreq2 = ifreq1 * idev

  ; random duration between p3/3 and p3
  idur = random(p3/3, p3)
  p3   = idur

  kfreq = expon:k(ifreq1, p3, ifreq2)

  ; amplitude with global tremolo
  iamp = random(0.01, .05)
  kamp = iamp * gktrem

  ; frequency-dependent amplitude (empirical): 1 at 80 Hz, 0.5 at 800 Hz, 0 at 8 kHz
  ipppp = ifreq1 / 8000
  iampf = 1 - ((log10(ipppp) / 2) + 1)

  asine = poscil:a(kamp, kfreq, gisine)   ; or gitri, girect

  ; random fixed stereo position
  ipan = random(0, 1)

  ; envelope: random attack and decay, sustain fills the rest
  iatt  = random(0.1, p3/4)
  idec  = random(0.5, p3*3/4)
  isus  = idur - iatt - idec
  inull = 0.0001
  aenv  = expseg:a(inull, iatt, 1, isus, 1, idec, inull)

  aout1 = asine * ipan       * aenv * iampf
  aout2 = asine * (1 - ipan) * aenv * iampf
  out(aout1, aout2)

  prints "\t sine %.2f - %.2f Hz \t %.2f s \t(<%.2f-%.2f-%.2f>) pan: %.2f (iampf:%.2f)\n", ifreq1, ifreq2, idur, iatt, isus, idec, ipan, iampf

  ; next harmonic for the next partial
  gkftharm = iindx + 1

  ; after 64 partials: move the fundamental up to one octave up or down
  ; (symmetric in octaves and limited, so it cannot drift away over hours)
  if iindx == 63 then
    ifactor      = 2^random(-1, 1)
    gigroundfreq = limit(gigroundfreq * ifactor, 27.5, 220)
    gkftharm     = 0
  endif

endin

;-----------------------------------------------------------
; instr 12: resonant filter on the summed output of instr 10,
;           with a random level and a moving stereo position
;-----------------------------------------------------------
instr 12

  ain1, ain2 monitor                 ; everything output so far in this cycle
  kfreq = gkffreq
  kbw   = 3 * kfreq / 2
  ares1 = reson(ain1, kfreq, kbw)
  ares2 = reson(ain2, kfreq, kbw)
  abal1 = balance(ares1, ain1)       ; restore the loudness after filtering
  abal2 = balance(ares2, ain2)
  kamp  = randomi:k(1, 3, 1)
  kpan  = randomi:k(0, 1, .5)
  aout1 = abal1 * kamp * kpan
  aout2 = abal2 * kamp * (1 - kpan)
  out(aout1, aout2)                  ; added on top of the dry signal

endin

;-----------------------------------------------------------
; instr 999: reverb on everything (dry + filtered)
;-----------------------------------------------------------
instr 999

  ain1, ain2 monitor
  arev1, arev2 reverbsc ain1, ain2, 0.85, 8000
  kamp  = randomi:k(0.5, 1, .5)      ; slowly changing reverb level
  aout1 = arev1 * kamp
  aout2 = arev2 * kamp
  out(aout1, aout2)

endin

</CsInstruments>
<CsScore>
#define DUR #36000#                  ; 10 hours
i1    0  $DUR
i12   0  $DUR                        ; resonance filter
i999  0  $DUR
e
</CsScore>
</CsoundSynthesizer>
