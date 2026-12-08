<CsoundSynthesizer>
<CsOptions>
-m0 -d -odac -A -+msg_color=0
</CsOptions>
<CsInstruments>

sr = 48000
ksmps = 128
nchnls = 2
0dbfs = 1.0
seed 0

opcode linesamphold,  k, kkkik
  ktrigf, kmin, kmax, iwave, klfof xin
  ;;ktrigf = trigger frequency
  ;;kmin = min value out
  ;;kmax = max value out
  ;;iwave = 1 or 4 wave: 1 - triangle, 4 - sawtooth
  ;;klfof = frequency LFO
  klfo=0.5+0.5*lfo(1, klfof, iwave) ;;phasor [0-1]
  ksh=kmin + (kmax-kmin)*samphold:k(klfo, metro(ktrigf))
  xout ksh
endop


instr 1

  itrigf = 5 
  kmin = 110 * (randomi:k(2^(-1/24), 2^(1/24), 3)) ; small deviation +/- 1/4-Tone 
  kmax = 330
  iwave = 1;; 1 - triangles; 4 - saw-tooth
  klfof = round(randomh:k(1, 4, 1))

  ksh linesamphold itrigf, kmin, kmax, iwave, klfof

  aosc vco 0.125, ksh, 3, 0.5, 1

  itrigt = 1/itrigf
  ienv = .4 ;[.1-9.9]
  aenv=triglinseg:a(metro:k(itrigf), 0, itrigt*ienv/10, 1, itrigt*(10-ienv)/10, 0)
  aout = aosc * aenv
  out(aout, aout)
  
endin

</CsInstruments>
<CsScore>
f 1 0 65536 10 1    ; a sine wave.
i1 0 100
e
</CsScore>
</CsoundSynthesizer>
