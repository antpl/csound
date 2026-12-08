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
-d -odac -m0 -A -+rtmidi=NULL
</CsOptions>
<CsInstruments>

sr = 48000
ksmps = 32
nchnls = 2
0dbfs = 1
seed(0)

gkrmfreq init 2

instr printstuff
  ires system_i 1, {{clear}} ;;only works in mac osx
  prints "\n\n\t ----------------"
  prints "\n\t keyboard actions "
  prints "\n\t ----------------"
  prints "\n\t 1-9 - enter freq of ring modulation"
  prints "\n\t r - record output to a file"
  prints "\n\t s - stop recording"
  prints "\n\t ----------------"
  prints "\n\t RM: %.2f", gkrmfreq
  prints "\n\t ----------------"
  
  prints "\n\n"
  
endin

instr keyboard

  schedule("printstuff", 0, 0.1)
  kres, kdown sensekey
  ;;114 = r
  ;;115 = s

  ktrigr = 0
  ktrigs = 0
  ktrige = 0

  
  if (kdown == 1 && kres == 114) then ;record
    ktrigr = 1
  endif
  if (kdown == 1 && kres == 115) then ;stop
    ktrigs = 1
  endif
  if (kdown == 1 && (kres >= 49 || kres <=  57)) then ; 1-9
    ktrige = 1
    kn = kres - 48
    if kn == 1 then
      gkrmfreq = random:i(0.1, 0.9)
    elseif kn == 2 then
      gkrmfreq = random:i(1, 10)
    elseif kn == 3 then
      gkrmfreq = random:i(10, 20)
    elseif kn == 4 then
      gkrmfreq = random:i(20, 50)
    elseif kn == 5 then
      gkrmfreq = random:i(50, 100)
    elseif kn == 6 then
      gkrmfreq = random:i(100, 300)
    elseif kn == 7 then
      gkrmfreq = random:i(300, 600)
    elseif kn == 8 then
      gkrmfreq = random:i(600, 1000)
    elseif kn == 9 then
      gkrmfreq = random:i(1000, 3000)
    endif

  endif
  


  
  schedkwhen(ktrigr, 0.1, 1, "recording", 0, 36000)
  schedkwhen(ktrigs, 0.1, 1, "stoprecording", 0, .1)
  schedkwhen(ktrige, 0.1, 1, "printstuff", 0, .1)

  ;  schedkwhen()
  
  ktrigr = 0
  ktrigs = 0
  ktrige = 0
  
endin

instr main

  ;; feedback signals: read here, written at the end of the instrument,
  ;; so the loop runs with a delay of one k-cycle (ksmps samples)
  fb1:a = init:i(random:i(0.5, 1))
  fb2:a = init:i(random:i(0.5, 1))

  ;; delay
  delin:a = sum(fb1, fb2)
  buf:a = delayr(0.5)
  delayed:a = deltap(0.01) ; delay time
  delayw(delin)

  ;; ring modulation
  krmfreq = gkrmfreq
  carrier:a = poscil(1, krmfreq)
  ringmod:a = carrier * delayed

  ;; reverb
  rev1:a, rev2:a = reverbsc(ringmod, ringmod, 0.75, sr/16)

  ;; parametric equalizer
  offset:i = 0.5
  fc1:k = randomi:k(29, 60  , 0.21+offset) ; frequencies
  fc2:k = randomi:k(61, 110, 0.51+offset)
  fc3:k = randomi:k(115, 200, 0.31+offset)
  fc4:k = randomi:k(218, 400, 0.41+offset)
  fc5:k = randomi:k(411, 700  , 0.21+offset) ; frequencies
  fc6:k = randomi:k(777, 1400, 0.51+offset)
  fc7:k = randomi:k(1500, 2500, 0.31+offset)
  fc8:k = randomi:k(2800, 5200, 0.41+offset)
  gain:k = 0.2 ; boost/cut as linear factor (1 = flat)
  qmin:i = ampdb(1)
  qmax1:i = ampdb(9)
  qmax2:i = ampdb(6)
  q1:k = randomi:k(qmin, qmax1, 0.4) ; filter Q
  q2:k = randomi:k(qmin, qmax1, 0.54)
  q3:k = randomi:k(qmin, qmax2, 0.34)
  q4:k = randomi:k(qmin, qmax2, 0.64)
  q5:k = randomi:k(qmin, qmax2, 0.4) ; filter Q
  q6:k = randomi:k(qmin, qmax2, 0.4)
  q7:k = randomi:k(qmin, qmax2, 0.3)
  q8:k = randomi:k(qmin, qmax2, 0.2)
  
  mode:i = 1 ; low shelving
  mix:k = randomi:k(0.5, 1, 0.345)
  eq1:a = pareq(sum(rev1 * mix, ringmod * (1 - mix)), fc1, gain, q1, mode)
  eq2:a = pareq(sum(rev2 * mix, ringmod * (1 - mix)), fc2, gain, q2, mode)
  eq3:a = pareq(sum(rev1 * mix, ringmod * (1 - mix)), fc3, gain, q3, mode)
  eq4:a = pareq(sum(rev2 * mix, ringmod * (1 - mix)), fc4, gain, q4, mode)
  eq5:a = pareq(sum(rev1 * mix, ringmod * (1 - mix)), fc5, gain, q5, mode)
  eq6:a = pareq(sum(rev2 * mix, ringmod * (1 - mix)), fc6, gain, q6, mode)
  eq7:a = pareq(sum(rev1 * mix, ringmod * (1 - mix)), fc7, gain, q7, mode)
  eq8:a = pareq(sum(rev2 * mix, ringmod * (1 - mix)), fc8, gain, q8, mode)

  ;; envelope
  declick:k = linseg(0, 0.5, 0, 1, 1, 1, 1)

  ;; outs
  level:i = db(-5)

  fb1 = sum((eq1 * declick * level), (eq3 * declick * level), (eq5 * declick * level), (eq7 * declick * level))
  fb2 = sum((eq2 * declick * level), (eq4 * declick * level), (eq6 * declick * level), (eq8 * declick * level))

  ;; envelope follower
  att:i = 0.1
  rel:i = 0.4
  env1:a = follow2(fb1, att, rel)
  env2:a = follow2(fb2, att, rel)

  ;;printks("\t\r peak: L = %.2f R = %.2f", 0.1, peak:k(downsamp(env1)), peak:k(downsamp(env2)))

  ;; amplitude control

  fb1 = (1 - limit:a(env1, 0.1, 1)) * fb1
  fb2 = (1 - limit:a(env2, 0.1, 1)) * fb2

  ;; send to physical output
  mainlevel:i = db(-3)
  cliplevel:i = db(0)
  meth:i = 0
  out(clip(fb1 * mainlevel, meth, cliplevel), clip(fb2 * mainlevel, meth, cliplevel))

endin


instr recording

  ktime timeinsts
  
  Sname = "rec_"
  Sdate dates
  ilen strlen Sdate
  ipos strindex Sdate, "\n"
  Sdates strsub Sdate, 0, ipos
  Sname strcat Sname, Sdates
  Sfilename strcat Sname, ".aiff"
  ;; absolute path: always next to where Csound was started, ignores SFDIR
  Sdir = pwd()
  Sfilename = strcat(Sdir, strcat("/", Sfilename))
  
  iformat = 8 ;;- 24-bit integers with a header (see iformat=2).;;;0; - 32-bit floating point samples without header (binary PCM multichannel file)
  gSlastrec = Sfilename
  ;; confirm immediately
  prints("\n\t recording to file: %s", Sfilename)

  ain1, ain2 monitor
  
  fout Sfilename, iformat, ain1, ain2

  ksec = ktime%60
  kmin = floor(ktime/60)
  ;; printks "*", 1

  ;printks " (%d:%d)", 1, kmin, ksec

  ktmin = floor(ktime/2)
  knewline changed2 ktmin
  printf "\r\t recording to file: ", knewline
  printf Sfilename, knewline
  printf " (%d:%d)", knewline, kmin, ksec

endin

instr stoprecording
  prints "\n\n\n\t STOP recording to ... "
  prints gSlastrec
  turnoff2 "recording", 0, 0
endin


schedule("main", 0, 60*60*24)
schedule("keyboard", 0, 60*60*24)



</CsInstruments>
<CsScore>
f0 z
</CsScore>
</CsoundSynthesizer>
