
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
;   1. The sound file is not included: set Ssmp (in instr 1)
;      to a sound file of your own (mono, stereo or
;      multichannel).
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

  ;; global reverb send buses (filled by instr 1, read and cleared by "reverb")
  garev1 init 0
  garev2 init 0

;-----------------------------------------------------------
; instr 1: sound file player + bit crusher + filters + delays
;-----------------------------------------------------------
instr 1

  ;; previous output, fed back into the crusher input
  aout1 init 0
  aout2 init 0

  ires=system_i(1, {{clear}})   ;; clear the terminal screen (macOS / Linux)

  ;;keyboard ------------------------------------------------
  ;; sense reads keys typed in the terminal: kres is the ASCII
  ;; code (48 = "0" ... 57 = "9"), kdown is 1 on a key press.
  ;; kfeed keeps its value until another number key is pressed.
  kfeed init 0
  kres, kdown sense
  if (kdown == 1 && kres == 48) then
    kfeed = 0
  elseif  (kdown == 1 && kres == 49) then
    kfeed = 0.1
  elseif  (kdown == 1 && kres == 50) then
    kfeed = 0.2
  elseif  (kdown == 1 && kres == 51) then
    kfeed = 0.3
  elseif  (kdown == 1 && kres == 52) then
    kfeed = 0.4
  elseif  (kdown == 1 && kres == 53) then
    kfeed = 0.5
  elseif  (kdown == 1 && kres == 54) then
    kfeed = 0.6
  elseif  (kdown == 1 && kres == 55) then
    kfeed = 0.7
  elseif  (kdown == 1 && kres == 56) then
    kfeed = 0.8
  elseif  (kdown == 1 && kres == 57) then
    kfeed =0.9
  endif

  ;;sound source --------------------------------------------
  ;; The sound file is NOT included in this repository.
  ;; Replace "frogpeak_norm.aiff" with a sound file of your own
  ;; (mono, stereo or multichannel; any format Csound reads,
  ;; e.g. wav, aiff, flac). Put the file in the same folder as
  ;; this .csd, or give its full path, e.g.
  ;;   Ssmp = "/path/to/your/sound.wav"
  ;; The file is looped, so short files work too.
  Ssmp = "frogpeak_norm.aiff"
  isch filenchnls Ssmp   ;; number of channels
  ibit filebit Ssmp      ;; bit depth of the file
  isr filesr Ssmp        ;; sample rate of the file

  ;; diskin2 args: file, pitch (1 = original), skip time, wrap (1 = loop)
  if isch == 1 then
    as1 diskin2 Ssmp, 1, 0, 1
    as2 = as1
  elseif isch == 2 then
    as1, as2 diskin2 Ssmp, 1, 0, 1
  else ;; more than 2 channels: use the first two
    aChs[] diskin2 Ssmp, 1, 0, 1
    as1 = aChs[0]
    as2 = aChs[1]
  endif

  prints "\n\t Playing "
  prints Ssmp
  prints " (%d channels / %d bits / %.1f kHz)\n", isch, ibit, isr/1000

  ;; mono sum of the file + output feedback scaled by kfeed,
  ;; soft-clipped (method 0 = Bram de Jong) to a limit of -3 dB.
  ;; The feedback is one control period (ksmps samples) late.
  asamp = clip(((as1 + as2) * 0.5 + sum(aout1, aout2) * kfeed), 0, db(-3))

  ;;;bit crusher ----------------------------------
  ;; quantize to kbit bits: 2^(kbit-1) steps for each polarity.
  ;; Replace the fixed value with the commented code to get a
  ;; random bit depth (1 - 5 bits) that changes over time.
  kbit = 2;round:k(randomh:k(1, 5, .5)) ;bit depth in bits
  klev = 2^(kbit-1) ;; quantization steps per polarity
  ;; round: quiet signals snap to 0 (gated, broken-up decays)
  ;; floor: never fully silent, adds DC offset and a grittier tone
  asamp = round:a(asamp * klev) / klev ;;change round/floor to see the differences!

  ;;stereo LP filter with resonance ---------------------------
  ;; two moogladder filters with independent random cutoff
  ;; (randomi: interpolated random values, 5 new values / s)
  ;; and resonance, so the left and right channels move apart.
  kflpf1 = randomi:k(100, 4000, 5)
  kflpf2 = randomi:k(60, 3000, 5)

  alpf1 moogladder asamp, kflpf1, randomi:k(0.6, 0.95, 4)
  alpf2 moogladder asamp, kflpf2, randomi:k(0.5, 0.98, 4)


  ;;delays ---------------------------------------------------
  ;; one feedback delay per channel (max. 2 s). The delay time
  ;; jumps randomly (randomh: held random values) between
  ;; 10 / 20 and 100 ms, and the feedback gain drifts slowly.

  idelm=2   ;; maximum delay time in seconds
  abuf1=delayr:a(idelm)
  adel1=deltap:a(randomh:k(0.01, 0.1, 1))
  delayw alpf1 + adel1*randomi:k(0.6, 0.9, 1)

  abuf2=delayr:a(idelm)
  adel2=deltap:a(randomh:k(0.02, 0.1, 1))
  delayw alpf2 + adel2*randomi:k(0.5, 0.96, 1)

  iamp = db(0)   ;; output gain in dB

  ;; dry filtered signal + delays. These are also the feedback
  ;; signals read at the top of the instrument.
  aout1 = (alpf1 + adel1) * iamp
  aout2 = (alpf2 + adel2) * iamp
  out(aout1, aout2)

  ;;console display -------------------------------------------
  ;; printf only prints when its trigger changes and is > 0:
  ;; here, when the bit depth changes or a key is pressed.
  ktrig=changed(kbit)

  prints "\n\t Feedback keys 0 - 9"
  prints "\n\t Bit Crusher\n"
  printf "\r\t Bit reduction: %d LPF: %.2f / %.2f Hz  feed: %.2f    ", ktrig+kdown, kbit, kflpf1, kflpf2, kfeed

  ;;reverb send ------------------------------------------------
  ;; krsend (0 - 1, drifting slowly) crossfades the filtered
  ;; signals between the reverb inputs: alpf1 goes to the left
  ;; bus with krsend, alpf2 to the right bus with 1 - krsend.
  ;; ksend (0.01 - 0.3) sets the delay sends: the right delay
  ;; gets ksend, the left delay gets 1 - ksend (0.7 - 0.99).
  ksend = randomi:k(0.01, 0.3, 3)
  krsend=randomi:k(0, 1, 0.666)
  garev1 += alpf1 * krsend     + adel1 * (1-ksend)
  garev2 += alpf2 * (1-krsend) + adel2 * ksend


endin

;-----------------------------------------------------------
; instr reverb: stereo reverb for the global send buses
;-----------------------------------------------------------
instr reverb
  ;; reverbsc args: input L, input R, feedback (room size), damping cutoff in Hz
  arev1, arev2 reverbsc garev1, garev2, 0.75, sr/8
  out(arev1, arev2)
  clear garev1, garev2   ;; empty the buses for the next control period
endin



;-----------------------------------------------------------

</CsInstruments>
<CsScore>
;; p1 instrument   p2 start   p3 duration (s)
;; named instruments must be quoted in the score
i1 0 100
i "reverb" 0 100
</CsScore>
</CsoundSynthesizer>
