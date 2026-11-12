;; Feedback network inspired by Jaap Vink
;;
;; A self-oscillating loop: delay -> ring modulator -> reverb ->
;; four parametric equalizers with slowly drifting frequencies ->
;; envelope-follower ducking -> back into the delay. The output is
;; soft-clipped below 0 dBFS.
;; The loop is started by a random DC offset and never repeats.
;;
;; Written in Csound 7 syntax.
;; Warning: feedback patch, start with a low monitoring level.
;;
;; Author: Luis Antunes Pena
;; License: This project is licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html). You are free to use, modify, and distribute this work, provided that derivative works remain under the same license. Please let the author know if you use the code. See [LICENSE](LICENSE) for the full terms.

<CsoundSynthesizer>
<CsOptions>
-d -odac -m0 -+rtmidi=NULL
</CsOptions>
<CsInstruments>

sr = 48000
ksmps = 32
nchnls = 2
0dbfs = 1
seed(0)

instr main

  ;; feedback signals: read here, written at the end of the instrument,
  ;; so the loop runs with a delay of one k-cycle (ksmps samples)
  fb1:a = init:a(random:i(0.5, 1))
  fb2:a = init:a(random:i(0.5, 1))

  ;; delay
  delin:a = sum(fb1, fb2)
  buf:a = delayr(0.5)
  delayed:a = deltap(0.01) ; delay time
  delayw(delin)

  ;; ring modulation
  carrier:a = poscil(1, 200)
  ringmod:a = carrier * delayed

  ;; reverb
  rev1:a, rev2:a = reverbsc(ringmod, ringmod, 0.85, sr/8)

  ;; parametric equalizer
  fc1:k = randomi:k(100, 500, 0.21) ; frequencies
  fc2:k = randomi:k(50, 800, 0.51)
  fc3:k = randomi:k(500, 1000, 0.31)
  fc4:k = randomi:k(800, 1000, 0.41)
  gain:k = 0.2 ; boost/cut as linear factor (1 = flat)
  qmin:i = ampdb(1)
  qmax1:i = ampdb(9)
  qmax2:i = ampdb(6)
  q1:k = randomi:k(qmin, qmax1, 0.4) ; filter Q
  q2:k = randomi:k(qmin, qmax1, 0.54)
  q3:k = randomi:k(qmin, qmax2, 0.34)
  q4:k = randomi:k(qmin, qmax2, 0.64)
  mode:i = 1 ; low shelving
  mix:k = randomi:k(0.5, 1, 0.345)
  eq1:a = pareq(sum(rev1 * mix, ringmod * (1 - mix)), fc1, gain, q1, mode)
  eq2:a = pareq(sum(rev2 * mix, ringmod * (1 - mix)), fc2, gain, q2, mode)
  eq3:a = pareq(sum(rev1 * mix, ringmod * (1 - mix)), fc3, gain, q3, mode)
  eq4:a = pareq(sum(rev2 * mix, ringmod * (1 - mix)), fc4, gain, q4, mode)

  ;; envelope
  declick:k = linseg(0, 0.5, 0, 1, 1, 1, 1)

  ;; outs
  level:i = db(-5)

  fb1 = sum((eq1 * declick * level), (eq3 * declick * level))
  fb2 = sum((eq2 * declick * level), (eq4 * declick * level))

  ;; envelope follower
  att:i = 0.1
  rel:i = 0.4
  env1:a = follow2(fb1, att, rel)
  env2:a = follow2(fb2, att, rel)

  printks("\r peak: L = %.2f R = %.2f", 0.1, peak:k(downsamp(env1)), peak:k(downsamp(env2)))

  ;; amplitude control

  fb1 = (1 - limit:a(env1, 0.1, 1)) * fb1
  fb2 = (1 - limit:a(env2, 0.1, 1)) * fb2

  ;; send to physical output
  mainlevel:i = db(-3)
  cliplevel:i = db(0)
  meth:i = 0
  out(clip(fb1 * mainlevel, meth, cliplevel), clip(fb2 * mainlevel, meth, cliplevel))

endin

schedule("main", 0, 60*60*24)

</CsInstruments>
<CsScore>
f0 z
</CsScore>
</CsoundSynthesizer>
