
<CsoundSynthesizer>
<CsOptions>
-d -odac -A -m0
</CsOptions>
<CsInstruments>

sr = 44100
ksmps = 128
nchnls = 2
0dbfs = 1.0
seed(0)

  garev1 init 0
  garev2 init 0

;-----------------------------------------------------------
instr 1

  aout1 init 0
  aout2 init 0
  
  ires=system_i(1, {{clear}})

  ;;keyboard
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
    kfeed =randomh:k(0.9, 0.96, 2)
  endif

  ;;kfeed=port(kfeed, 0.01)
  
  ;sound source	
  Sdir = "/Users/luisantunespena/arbeit/samples/text/"
  Sfile = "frogpeak_norm.aiff"
  Ssmp strcat Sdir, Sfile
  isch filenchnls Ssmp
  ibit filebit Ssmp
  isr filesr Ssmp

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
  prints Sfile
  prints " (%d channels / %d bits / %.1f kHz)\n", isch, ibit, isr/1000

  asamp = clip(((as1 + as2) * 0.5 + sum(aout1, aout2) * kfeed), 0, db(-3)) ;; mono sum, kept within +/-1 + additional feedback

  ;;;bit crusher ----------------------------------
  kbit = 2;round:k(randomh:k(1, 5, .5)) ;bit depth in bits
  klev = 2^(kbit-1) ;; quantization steps per polarity
  asamp = round:a(asamp * klev) / klev ;;change round/floor to see the differences!
  
  ;;add a stereo LP filter with resonance
  kflpf1 = randomi:k(100, 4000, 5)
  kflpf2 = randomi:k(60, 3000, 5)
  
  alpf1 moogladder asamp, kflpf1, randomi:k(0.6, 0.95, 4)
  alpf2 moogladder asamp, kflpf2, randomi:k(0.5, 0.98, 4)
  

  ;;add delays --------------

  idelm=2
  abuf1=delayr:a(idelm)
  adel1=deltap:a(randomh:k(0.01, 0.1, 1))
  delayw alpf1 + adel1*randomi:k(0.6, 0.9, 1)
  
  abuf2=delayr:a(idelm)
  adel2=deltap:a(randomh:k(0.02, 0.1, 1))
  delayw alpf2 + adel2*randomi:k(0.5, 0.96, 1)
  
  iamp = db(0)

  aout1 = (alpf1 + adel1) * iamp
  aout2 = (alpf2 + adel2) * iamp
  out(aout1, aout2)

  ktrig=changed(kbit)

  prints "\n\t Feedback kyes 0 - 9"
  prints "\n\t Bit Crusher\n"
  printf "\r\t Bit reduction: %d LPF: %.2f / %.2f Hz  feed: %.2f    ", ktrig+kdown, kbit, kflpf1, kflpf2, kfeed

  ksend = randomi:k(0.01, 0.3, 3)
  garev1 += asamp * ksend
  garev2 += adel2 * ksend

 
endin

instr reverb
  arev1, arev2 reverbsc garev1, garev2, 0.75, sr/8
  out(arev1, arev2)
  clear garev1, garev2
endin



;-----------------------------------------------------------

</CsInstruments>
<CsScore>
i1 0 100
i "reverb" 0 100
</CsScore>
</CsoundSynthesizer>
