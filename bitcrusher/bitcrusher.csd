
<CsoundSynthesizer>
<CsOptions>
-d -odac -A -m0
</CsOptions>
<CsInstruments>

;===========================================================
; bitcrusher.csd
; Author: Luís Antunes Pena
; http://luisantunespena.eu
;
; A bit crusher with live-controlled feedback, randomly
; moving resonant low-pass filters, feedback delays and a
; reverb send.
;
; Signal flow
;   sound file -> mono sum (+ feedback from the output)
;              -> soft clip -> bit reduction
;              -> 2 x moogladder low-pass (left / right)
;              -> 2 x feedback delay
;              -> output
;   filters + delays -> reverb send (randomly moving balance)
;                    -> reverbsc
;
; Keyboard control (type into the terminal running Csound)
;   0      feedback off
;   1 - 8  feedback amount 0.1 - 0.8
;   9      feedback amount 0.9
;
; Usage
;   1. The sound file is not included: set smp (in instr
;      bitcrusher) to a sound file of your own (mono, stereo
;      or multichannel).
;   2. Run from a terminal so the keys reach the program:
;        csound bitcrusher.csd
;
; CsOptions
;   -d     suppress function table displays
;   -odac  real-time audio output
;   -A     AIFF format (only used when writing to a file)
;   -m0    minimal console messages
;
; Requires Csound 7.
;===========================================================

sr = 44100
ksmps = 128
nchnls = 2
0dbfs = 1.0
seed(0)        ;; seed random generators from the clock: different result on each run

  ;; global reverb send buses (filled by bitcrusher, read and cleared by reverb)
  rev1@global:a = init(0)
  rev2@global:a = init(0)

;-----------------------------------------------------------
; instr bitcrusher: sound file player + bit crusher + filters + delays
;-----------------------------------------------------------
instr bitcrusher

  ;; previous output, fed back into the crusher input
  out1:a = init(0)
  out2:a = init(0)

  clr:i = systemi(1, {{clear}})   ;; clear the terminal screen (macOS / Linux)

  ;;keyboard ------------------------------------------------
  ;; sense reads keys typed in the terminal: res is the ASCII
  ;; code (48 = "0" ... 57 = "9"), down is 1 on a key press.
  ;; feed keeps its value until another number key is pressed.
  feed:k = init(0)
  res:k, down:k = sense()
  if (down == 1 && res == 48) then
    feed = 0
  elseif  (down == 1 && res == 49) then
    feed = 0.1
  elseif  (down == 1 && res == 50) then
    feed = 0.2
  elseif  (down == 1 && res == 51) then
    feed = 0.3
  elseif  (down == 1 && res == 52) then
    feed = 0.4
  elseif  (down == 1 && res == 53) then
    feed = 0.5
  elseif  (down == 1 && res == 54) then
    feed = 0.6
  elseif  (down == 1 && res == 55) then
    feed = 0.7
  elseif  (down == 1 && res == 56) then
    feed = 0.8
  elseif  (down == 1 && res == 57) then
    feed = 0.9
  endif

  ;;sound source --------------------------------------------
  ;; The sound file is NOT included in this repository.
  ;; Replace "frogpeak_norm.aiff" with a sound file of your own
  ;; (mono, stereo or multichannel; any format Csound reads,
  ;; e.g. wav, aiff, flac). Put the file in the same folder as
  ;; this .csd, or give its full path, e.g.
  ;;   smp:S = "/path/to/your/sound.wav"
  ;; The file is looped, so short files work too.
  smp:S = "frogpeak_norm.aiff"
  nch:i = filenchnls(smp)     ;; number of channels
  nbit:i = filebit(smp)       ;; bit depth of the file
  smpsr:i = filesr(smp)       ;; sample rate of the file

  ;; diskin2 args: file, pitch (1 = original), skip time, wrap (1 = loop)
  s1:a = init(0)
  s2:a = init(0)
  if nch == 1 then
    s1 = diskin2(smp, 1, 0, 1)
    s2 = s1
  elseif nch == 2 then
    s1, s2 = diskin2(smp, 1, 0, 1)
  else ;; more than 2 channels: use the first two
    chs:a[] = diskin2(smp, 1, 0, 1)
    s1 = chs[0]
    s2 = chs[1]
  endif

  prints("\n\t Playing ")
  prints(smp)
  prints(" (%d channels / %d bits / %.1f kHz)\n", nch, nbit, smpsr/1000)

  ;; mono sum of the file + output feedback scaled by feed,
  ;; soft-clipped (method 0 = Bram de Jong) to a limit of -3 dB.
  ;; The feedback is one control period (ksmps samples) late.
  samp:a = clip(((s1 + s2) * 0.5 + sum(out1, out2) * feed), 0, db(-3))

  ;;;bit crusher ----------------------------------
  ;; quantize to bit bits: 2^(bit-1) steps for each polarity.
  ;; Replace the fixed value with the commented code to get a
  ;; random bit depth (1 - 5 bits) that changes over time.
  bit:k = 2;round:k(randomh:k(1, 5, .5)) ;bit depth in bits
  lev:k = 2^(bit-1) ;; quantization steps per polarity
  ;; round: quiet signals snap to 0 (gated, broken-up decays)
  ;; floor: never fully silent, adds DC offset and a grittier tone
  samp = round:a(samp * lev) / lev ;;change round/floor to see the differences!

  ;;stereo LP filter with resonance ---------------------------
  ;; two moogladder filters with independent random cutoff
  ;; (randomi: interpolated random values, 5 new values / s)
  ;; and resonance, so the left and right channels move apart.
  flpf1:k = randomi:k(100, 4000, 5)
  flpf2:k = randomi:k(60, 3000, 5)

  lpf1:a = moogladder(samp, flpf1, randomi:k(0.6, 0.95, 4))
  lpf2:a = moogladder(samp, flpf2, randomi:k(0.5, 0.98, 4))


  ;;delays ---------------------------------------------------
  ;; one feedback delay per channel (max. 2 s). The delay time
  ;; jumps randomly (randomh: held random values) between
  ;; 10 / 20 and 100 ms, and the feedback gain drifts slowly.

  delm:i = 2   ;; maximum delay time in seconds
  buf1:a = delayr(delm)
  del1:a = deltap(randomh:k(0.01, 0.1, 1))
  delayw(lpf1 + del1*randomi:k(0.6, 0.9, 1))

  buf2:a = delayr(delm)
  del2:a = deltap(randomh:k(0.02, 0.1, 1))
  delayw(lpf2 + del2*randomi:k(0.5, 0.96, 1))

  outgain:i = db(0)   ;; output gain in dB

  ;; dry filtered signal + delays. These are also the feedback
  ;; signals read at the top of the instrument.
  out1 = (lpf1 + del1) * outgain
  out2 = (lpf2 + del2) * outgain
  out(out1, out2)

  ;;console display -------------------------------------------
  ;; printf only prints when its trigger changes and is > 0:
  ;; here, when the bit depth changes or a key is pressed.
  bitchange:k = changed(bit)

  prints("\n\t Feedback keys 0 - 9")
  prints("\n\t Bit Crusher\n")
  printf("\r\t Bit reduction: %d LPF: %.2f / %.2f Hz  feed: %.2f    ", bitchange+down, bit, flpf1, flpf2, feed)

  ;;reverb send ------------------------------------------------
  ;; rsend (0 - 1, drifting slowly) crossfades the filtered
  ;; signals between the reverb inputs: lpf1 goes to the left
  ;; bus with rsend, lpf2 to the right bus with 1 - rsend.
  ;; dsend (0.01 - 0.3) sets the delay sends: the right delay
  ;; gets dsend, the left delay gets 1 - dsend (0.7 - 0.99).
  dsend:k = randomi:k(0.01, 0.3, 3)
  rsend:k = randomi:k(0, 1, 0.666)
  rev1 += lpf1 * rsend     + del1 * (1-dsend)
  rev2 += lpf2 * (1-rsend) + del2 * dsend


endin

;-----------------------------------------------------------
; instr reverb: stereo reverb for the global send buses
;-----------------------------------------------------------
instr reverb
  ;; reverbsc args: input L, input R, feedback (room size), damping cutoff in Hz
  outl:a, outr:a = reverbsc(rev1, rev2, 0.75, sr/8)
  out(outl, outr)
  clear(rev1, rev2)   ;; empty the buses for the next control period
endin



;-----------------------------------------------------------

</CsInstruments>
<CsScore>
;; p1 instrument   p2 start   p3 duration (s)
;; named instruments must be quoted in the score
i "bitcrusher" 0 100
i "reverb" 0 100
</CsScore>
</CsoundSynthesizer>
