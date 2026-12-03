<table>
<thead>
<tr><th colspan="6">Technical Report Documentation Page</th></tr>
</thead>
<tbody>
<tr><td colspan="3">1. Report No.<br>PS/Í-1104 R.1</td><td colspan="3">2. Report Date<br>2026/12/03</td></tr>
<tr><td colspan="6">3. Title<br>REAL-TIME CLOCK AND TIMER HARDWARE OF THE V0309S STANDARD</td></tr>
<tr><td colspan="6">4. Author(s)<br>P.K. — 619851078911877 , kokain@v31null.de</td></tr>
<tr><td colspan="3">a. Performing Organization Name(s) and Address(es)<br>Kokain laboratories — team@kl.pz</td><td colspan="3">b. Sponsoring/Monitoring Agency Name(s) and Address(es)</td></tr>
<tr><td colspan="6">6. Abstract<br>This document sets the hardware specification for real-time clock and timer integrated circuits implementing the V0309S STANDARD (PS/Í-1103 R.2) for machines compliant with Kokain laboratories' KL26BmA architecture (TS-387975334). It sets out the 3¹² Hz time base and oscillator accuracy grades, the exact integer stellar-second calendar engine and rollover rules, the memory-mapped register layout and atomic shadow-latching interface, the TRUÞ hardware write gate for clock adjustments and signed official leap seconds, battery backup switchover and oscillator-stop detection, and the mandatory conformance test vectors.</td></tr>
<tr><td colspan="3" rowspan="2">7. Key Words<br>V0309S STANDARD, PS/Í-1103, KL26BmA, real-time clock, RTC, timer, 3¹² Hz, TCXO, OCXO, CSAC, aging, stellar second, official leap second, shadow latching, monotonic tick, TRUÞ, VBAT, oscillator-stop flag, IEC 60679</td><td colspan="3">8. Distribution Statement</td></tr>
<tr><td>a. Report<br>A; Approved for public release: distribution is unlimited, no restrictions.</td><td>b. Abstract<br>A; Approved for public release: distribution is unlimited, no restrictions.</td><td>ú. This page<br>A; Approved for public release: distribution is unlimited, no restrictions.</td></tr>
<tr><td colspan="3">9. Security Classif. (of this document)<br><b>UNCLASSIFIED</b></td><td colspan="3">10. №ⁱ OF PP.<br>15</td></tr>
</tbody>
</table>

# ( A ) INTRODUCTION

## ( a ) Table of Contents

- [( A ) INTRODUCTION](#aintroduction)
  - [( b ) List of Figures](#blist-of-figures)
  - [( ú ) List of Tables](#úlist-of-tables)
  - [( u ) Notice](#unotice)
  - [( ù ) Foreword](#ùforeword)
  - [( g ) Scope and Purpose](#gscope-and-purpose)
  - [( d ) Notation](#dnotation)
- [( B ) TIME BASE AND OSCILLATOR](#btime-base-and-oscillator)
  - [( a ) Frequency](#afrequency)
  - [( b ) Accuracy Grades and Aging](#baccuracy-grades-and-aging)
  - [( ú ) Digital Calibration](#údigital-calibration)
- [( Ú ) CALENDAR ENGINE AND ROLLOVER](#úcalendar-engine-and-rollover)
  - [( a ) Exact Stellar-Second Accumulator](#aexact-stellar-second-accumulator)
  - [( b ) Day Length](#bday-length)
  - [( ú ) Rollover Sequence](#úrollover-sequence)
- [( U ) REGISTER INTERFACE AND LATCHING](#uregister-interface-and-latching)
  - [( a ) Register Map](#aregister-map)
  - [( b ) Atomic Shadow-Latching](#batomic-shadow-latching)
  - [( ú ) Monotonic Tick Counter](#úmonotonic-tick-counter)
- [( Ù ) PRIVILEGE AND OFFICIAL LEAP SECONDS](#ùprivilege-and-official-leap-seconds)
  - [( a ) TRUÞ Hardware Write Gate](#atruþ-hardware-write-gate)
  - [( b ) Official Leap-Second Arming](#bofficial-leap-second-arming)
- [( G ) POWER AND RETENTION](#gpower-and-retention)
  - [( a ) Backup Switchover](#abackup-switchover)
  - [( b ) Oscillator-Stop Flag](#boscillator-stop-flag)
- [( D ) CONFORMANCE AND TEST VECTORS](#dconformance-and-test-vectors)
  - [( a ) Environmental and Stability Tests](#aenvironmental-and-stability-tests)
  - [( b ) Boundary Rollover Vectors](#bboundary-rollover-vectors)
- [( E ) FORMAL SPECIFICATION](#eformal-specification)
- [( Ż ) GLOSSARY](#żglossary)
- [( Z ) REFERENCES](#zreferences)

## ( b ) List of Figures

- [Figure Ú-1 Rollover Chain](#figure-ú-1)
- [Figure U-1 Register Layout of Device Class Í](#figure-u-1)
- [Figure U-2 Atomic Shadow-Latching on Read](#figure-u-2)
- [Figure Ù-1 TRUÞ Hardware Write Gate and Leap-Second Arming](#figure-ù-1)

## ( ú ) List of Tables

- [Table B-1 Oscillator Accuracy Grades](#table-b-1)
- [Table Ú-1 Length of the Day](#table-ú-1)
- [Table U-1 Register Map of Device Class Í](#table-u-1)
- [Table D-1 Mandatory Boundary Rollover Vectors](#table-d-1)

## ( u ) Notice

The contents of this document reflect the views of the author, who is responsible for the facts and the accuracy of the data presented herein. This document sets the hardware requirements for real-time clock and timer devices implementing PS/Í-1103 R.2. However, Kokain laboratories does not act as a confirmation agency. Manufacturers are tasked with the conformance of their own devices with this standard. Kokain laboratories does not endorse products or manufacturers. Trade or manufacturer's names appear herein only because they are considered essential to the objective of this document. Textual, programmatic, and media content published across these services is made available under the terms of the v31n license. No statutory copyright, proprietary monopoly, or reservation of rights subsists in these works. Any person is granted full, unconditional, and irrevocable permission to access, copy, modify, adapt, distribute, or incorporate all materials for any purpose, without formality, fee, or prior authorization. The constitutive Latin charter and legal terms of this declaration are recorded in the system registry and resp. places.

## ( ù ) Foreword

Conventional binary real-time clock integrated circuits, such as the Motorola MC146818 and the Analog Devices DS3231, store Gregorian date and time fields in binary-coded decimal with fixed 60-second minutes and cannot natively represent the 240-second last minute, the stellar second, or the 86,402-second double-leap day of the V0309S STANDARD (PS/Í-1103 R.2). This document specifies the hardware contract for time-chip manufacturers building native balanced-ternary clock and timer devices for machines compliant with Kokain laboratories' KL26BmA architecture (TS-387975334).

§ ( B ) sets the 3¹² Hz time base, accuracy grades, aging limits and digital calibration. § ( Ú ) sets the exact integer stellar-second engine and rollover rules. § ( U ) sets the memory-mapped register map, shadow-latching read protocol and monotonic tick counter. § ( Ù ) sets the TRUÞ hardware write gate and signed official leap-second arming. § ( G ) sets battery switchover and oscillator-stop detection. § ( D ) sets environmental qualification and mandatory test vectors. § ( E ) gives the complete self-contained Lean 4 formal specification, § ( Ż ) gives the glossary, and § ( Z ) the references.

P.K.

## ( g ) Scope and Purpose

This document applies to every integrated circuit, silicon block, or hardware module that provides wall-clock time under PS/Í-1103 R.2 and monotonic timer interrupts to a machine compliant with Kokain laboratories' KL26BmA architecture (TS-387975334). Its formal reference specification is the Lean module psí1104r1 (project TS-746159113).

## ( d ) Notation

All multi-trit registers are 24-trit balanced-ternary words (little-endian) unless stated otherwise. Each trit takes one of the three states 0, 1, or 2. Numbers of more than four digits are grouped by commas, as in 531,441.

A reference to a part of this document gives the sign § followed by the division and the part, as in § ( Ú/( a ) ). Tables and figures are numbered by division, as in Table B-1 and Figure Ú-1. The requirements of this document are stated with shall, and each binds unless stated otherwise. Should denotes a recommendation, and may denotes a permission.

# ( B ) TIME BASE AND OSCILLATOR

## ( a ) Frequency

The internal time base shall generate exactly 3¹² = 531,441 ticks per SI second, corresponding to a nominal tick period of approximately 1.881676 µs. The sub-second register SUB shall count from 0 to 531,440 inclusive and wrap to 0 on the 531,441ˢᵗ tick.

## ( b ) Accuracy Grades and Aging

Every conforming device shall declare its accuracy grade from Table B-1 over its rated operating temperature range, which shall be at least −40 °C to +85 °C for industrial and system-board parts. Uncompensated quartz crystals exceeding ±2.0 ppm over temperature shall not be marketed as conforming to Grades A, B, or Ú.

<table id="table-b-1">
<caption>Table B-1 Oscillator Accuracy Grades</caption>
<thead>
<tr><th>Grade</th><th>Oscillator Class</th><th>Frequency Stability (Temp.)</th><th>Max Aging (Year 1)</th><th>Max Drift / Year</th></tr>
</thead>
<tbody>
<tr><td>Grade A</td><td>TCXO (Temperature-Compensated)</td><td>≤ ±2.0 ppm</td><td>≤ ±1.0 ppm</td><td>≈ ±63 s</td></tr>
<tr><td>Grade B</td><td>OCXO (Oven-Controlled)</td><td>≤ ±0.05 ppm</td><td>≤ ±0.1 ppm</td><td>≈ ±1.6 s</td></tr>
<tr><td>Grade Ú</td><td>CSAC / Atomic Reference</td><td>≤ ±0.0001 ppm</td><td>≤ ±0.0005 ppm</td><td>≈ ±3.2 ms</td></tr>
</tbody>
</table>

## ( ú ) Digital Calibration

A conforming device shall provide a signed 24-trit digital calibration register CAL allowing frequency trimming in steps no coarser than 0.1 ppm over a range of at least ±25 ppm. Applying a new value to CAL shall adjust the oscillator rate smoothly without introducing backward steps in TICK or SEC.

# ( Ú ) CALENDAR ENGINE AND ROLLOVER

## ( a ) Exact Stellar-Second Accumulator

The device shall determine whether Julian Day Number j carries a stellar second by exact integer arithmetic matching PS/Í-1103 R.2 § ( B/( u.i. ) ), using the irreducible constants N = 1,239,680,875,657,316 and D = 12,534,222,648,891,931. Day j carries a stellar second if and only if ⌊(j − 1) × N ÷ D⌋ < ⌊j × N ÷ D⌋.

Floating-point approximation and truncated decimal constants shall not be used. A hardware implementation may maintain the running remainder r = (j × N) mod D across midnight rollovers so that each day boundary requires only one integer addition of N and comparison against D.

## ( b ) Day Length

The length of day j in seconds is determined jointly by the stellar-second predicate of § ( Ú/( a ) ) and the official-leap-second trit L (1 when absent, 2 when present). Table Ú-1 sets the length of the day in each case.

<table id="table-ú-1">
<caption>Table Ú-1 Length of the Day</caption>
<thead>
<tr><th>Stellar Second</th><th>Official Leap Second (L)</th><th>Last Second of the Day</th><th>Seconds in the Day</th></tr>
</thead>
<tbody>
<tr><td>1 (No)</td><td>1 (No)</td><td>11:57:240 PM</td><td>86,400</td></tr>
<tr><td>2 (Yes)</td><td>1 (No)</td><td>11:57:241 PM</td><td>86,401</td></tr>
<tr><td>1 (No)</td><td>2 (Yes)</td><td>11:57:241 PM</td><td>86,401</td></tr>
<tr><td>2 (Yes)</td><td>2 (Yes)</td><td>11:57:242 PM</td><td>86,402</td></tr>
</tbody>
</table>

## ( ú ) Rollover Sequence

On each 3¹² Hz tick, the monotonic counter TICK shall increment by 1 unconditionally. In parallel, SUB shall increment by 1 while SUB < 531,440. When SUB equals 531,440, the next tick shall wrap SUB to 0 and advance the second counter: if SEC is less than the length of the current day given by Table Ú-1, SEC shall increment by 1; otherwise SEC shall reset to 1, JDN shall increment by 1, the official-leap-second trit L shall take the state 2 if ARM_LEAP equals the new JDN and 1 otherwise, and ARM_LEAP shall reset to 0 once consumed. Figure Ú-1 illustrates this rollover chain.

<p id="figure-ú-1" align="center"><img src="nżúù/ú-1.svg" alt="Figure Ú-1 Rollover Chain"></p>

Figure Ú-1 Rollover Chain

# ( U ) REGISTER INTERFACE AND LATCHING

## ( a ) Register Map

The device shall occupy device class Í (+12) in the physical device window of KL26BmA. Registers are 24-trit aligned word slots counted from the bottom of the window. Table U-1 sets out each slot and its access rules, and Figure U-1 shows their arrangement.

<table id="table-u-1">
<caption>Table U-1 Register Map of Device Class Í</caption>
<thead>
<tr><th>Slot</th><th>Name</th><th>Access</th><th>Contents</th></tr>
</thead>
<tbody>
<tr><td>0</td><td>JDN</td><td>RO (OS/USER), RW (TRUÞ)</td><td>Current Julian Day Number (JST baseline)</td></tr>
<tr><td>1</td><td>SEC</td><td>RO (OS/USER), RW (TRUÞ)</td><td>Ordinal second of day (1 to 86,400 / 86,401 / 86,402)</td></tr>
<tr><td>2</td><td>SUB</td><td>RO</td><td>Sub-second tick (0 to 531,440); read latches shadow copy</td></tr>
<tr><td>3</td><td>DAYFLAGS</td><td>RO</td><td>Trit 1: stellar second today (2 yes, 1 no); Trit 2: official leap second today (2 yes, 1 no); other trits 1</td></tr>
<tr><td>4</td><td>TICK_LO</td><td>RO</td><td>Low 24 trits of monotonic tick counter; read latches TICK_HI</td></tr>
<tr><td>5</td><td>TICK_HI</td><td>RO</td><td>High 24 trits of monotonic tick counter (shadow-latched)</td></tr>
<tr><td>6</td><td>STATUS</td><td>RO (OS/USER), RW (TRUÞ)</td><td>Trit 1: OSF (2 oscillator stopped since last clear, 1 valid; TRUÞ writes 1 to clear); Trit 2: VBAT active (2 yes, 1 no); other trits 1</td></tr>
<tr><td>7</td><td>ARM_LEAP</td><td>RO (OS/USER), RW (TRUÞ)</td><td>Scheduled JDN of next official leap second (0 = none armed)</td></tr>
<tr><td>8</td><td>CAL</td><td>RO (OS/USER), RW (TRUÞ)</td><td>Digital frequency trim register</td></tr>
</tbody>
</table>

<p id="figure-u-1" align="center"><img src="nżúù/u-1.svg" alt="Figure U-1 Register Layout of Device Class Í"></p>

Figure U-1 Register Layout of Device Class Í

## ( b ) Atomic Shadow-Latching

Reading SUB (slot 2) shall atomically copy JDN, SEC, SUB, and DAYFLAGS into an internal shadow buffer. Subsequent reads of JDN, SEC, and DAYFLAGS shall return the latched snapshot until the next read of SUB, guaranteeing that a second or midnight rollover between bus reads never yields a torn timestamp. Likewise, reading TICK_LO (slot 4) shall atomically latch TICK_HI (slot 5) while the live counters continue uninterrupted. Figure U-2 illustrates this latching mechanism.

<p id="figure-u-2" align="center"><img src="nżúù/u-2.svg" alt="Figure U-2 Atomic Shadow-Latching on Read"></p>

Figure U-2 Atomic Shadow-Latching on Read

## ( ú ) Monotonic Tick Counter

The 48-trit counter formed by TICK_HI and TICK_LO shall reset to 0 on power-on reset, shall increment by 1 on every 3¹² Hz tick, and shall never decrease or jump when TRUÞ adjusts JDN, SEC, ARM_LEAP, or CAL. The processor's TIMECMP system register compares against TICK to raise timer interrupts on interrupt line Í.

# ( Ù ) PRIVILEGE AND OFFICIAL LEAP SECONDS

## ( a ) TRUÞ Hardware Write Gate

The device shall inspect the bus privilege trit on every write transaction. Writes to JDN, SEC, STATUS, ARM_LEAP, and CAL shall succeed only when the accessor privilege is TRUÞ (trit 2). Any write from OS (trit 1) or USER (trit 0) shall leave the device state unchanged and signal an access fault.

## ( b ) Official Leap-Second Arming

Because official leap seconds announced in IERS Bulletin C cannot be predicted in advance, no device shall hard-code future official leap seconds beyond manufacture. An OS requesting a leap-second schedule or clock correction shall invoke TRUÞ through TCALL. TRUÞ shall verify a cryptographic signature from a competent time or standards authority before writing ARM_LEAP, JDN, or SEC. Figure Ù-1 illustrates this path and the hardware write gate.

<p id="figure-ù-1" align="center"><img src="nżúù/ù-1.svg" alt="Figure Ù-1 TRUÞ Hardware Write Gate and Leap-Second Arming"></p>

Figure Ù-1 TRUÞ Hardware Write Gate and Leap-Second Arming

# ( G ) POWER AND RETENTION

## ( a ) Backup Switchover

The device shall provide a backup supply pin VBAT, intended for a coin cell or supercapacitor, with automatic glitchless switchover when main VDD falls below the switchover threshold. Switchover shall neither drop nor duplicate any 3¹² Hz tick. Maximum backup current IBAT shall be stated in the device datasheet and should not exceed 1 µA for Grade A parts at 25 °C.

## ( b ) Oscillator-Stop Flag

If both VDD and VBAT fail, or if the oscillator halts for any reason, the hardware shall latch STATUS trit 1 (OSF = 2). OSF shall remain in state 2 until explicitly cleared to 1 by TRUÞ after re-synchronising JDN and SEC.

# ( D ) CONFORMANCE AND TEST VECTORS

## ( a ) Environmental and Stability Tests

Manufacturers shall qualify frequency stability over temperature, startup stabilization time, and first-year aging in accordance with IEC 60679-1 test methods.

## ( b ) Boundary Rollover Vectors

Every conforming device shall pass the rollover test vectors of Table D-1, matching the formal reference module psí1104r1.

<table id="table-d-1">
<caption>Table D-1 Mandatory Boundary Rollover Vectors</caption>
<thead>
<tr><th>Case</th><th>Date (JST)</th><th>JDN</th><th>ARM_LEAP / L</th><th>Last Second</th><th>Next Tick State</th></tr>
</thead>
<tbody>
<tr><td>Ordinary day</td><td>2026 06⁄12</td><td>2461204</td><td>L = 1</td><td>86,400 (11:57:240 PM)</td><td>JDN 2461205, SEC 1, SUB 0, L = 1</td></tr>
<tr><td>Double-leap day</td><td>2017 01⁄01</td><td>2457755</td><td>L = 2 (stellar + official)</td><td>86,402 (11:57:242 PM)</td><td>JDN 2457756, SEC 1, SUB 0, L = 1</td></tr>
<tr><td>Armed rollover</td><td>2016 12⁄31 → 2017 01⁄01</td><td>2457754</td><td>ARM_LEAP = 2457755</td><td>86,400</td><td>JDN 2457755, SEC 1, SUB 0, L = 2, ARM_LEAP = 0</td></tr>
</tbody>
</table>

# ( E ) FORMAL SPECIFICATION

The following Lean 4 source is self-contained (zero external imports) and formally proves the 3¹² Hz time base, exact integer stellar-second day lengths, rollover validity, strict tick monotonicity, shadow-latch stability, TRUÞ-only write gating, and the boundary vectors of Table D-1.

```lean
namespace PSÍ1104R1

inductive Trit where
  | t0 | t1 | t2
  deriving DecidableEq, Repr

open Trit

def psí1104r1_B_a__Ticks_Per_Second : Nat := 531441

theorem ticks_per_second_pow3 : psí1104r1_B_a__Ticks_Per_Second = 3 ^ 12 := rfl

def psí1104r1_Ú_a__Stellar_Num : Int := 1239680875657316

def psí1104r1_Ú_a__Stellar_Den : Int := 12534222648891931

def psí1104r1_Ú_a__Has_Stellar_Second (j : Int) : Trit :=
  if (j - 1) * psí1104r1_Ú_a__Stellar_Num / psí1104r1_Ú_a__Stellar_Den <
     j * psí1104r1_Ú_a__Stellar_Num / psí1104r1_Ú_a__Stellar_Den
  then t2 else t1

def psí1104r1_Ú_b__Day_Length (j : Int) (officialLeap : Trit) : Nat :=
  86400 +
  (if psí1104r1_Ú_a__Has_Stellar_Second j = t2 then 1 else 0) +
  (if officialLeap = t2 then 1 else 0)

theorem day_length_bounds (j : Int) (l : Trit) :
    86400 <= psí1104r1_Ú_b__Day_Length j l /\ psí1104r1_Ú_b__Day_Length j l <= 86402 := by
  unfold psí1104r1_Ú_b__Day_Length
  cases psí1104r1_Ú_a__Has_Stellar_Second j <;> cases l <;> decide

structure Snapshot where
  jdn : Int
  sec : Nat
  sub : Nat
  stellar : Trit
  officialLeap : Trit
  deriving DecidableEq, Repr

structure RTCState where
  jdn : Int
  sec : Nat
  sub : Nat
  officialLeap : Trit
  armedLeapJdn : Option Int
  tick : Nat
  osf : Trit
  cal : Int
  latch : Option Snapshot
  deriving DecidableEq, Repr

def Valid (s : RTCState) : Prop :=
  s.sub < psí1104r1_B_a__Ticks_Per_Second /\
  1 <= s.sec /\ s.sec <= psí1104r1_Ú_b__Day_Length s.jdn s.officialLeap

def psí1104r1_Ú_ú__Step_Tick (s : RTCState) : RTCState :=
  if s.sub + 1 < psí1104r1_B_a__Ticks_Per_Second then
    { s with sub := s.sub + 1, tick := s.tick + 1 }
  else if s.sec < psí1104r1_Ú_b__Day_Length s.jdn s.officialLeap then
    { s with sub := 0, sec := s.sec + 1, tick := s.tick + 1 }
  else
    let nextJdn := s.jdn + 1
    let fired := s.armedLeapJdn == some nextJdn
    let nextLeap := if fired then t2 else t1
    let nextArmed := if fired then none else s.armedLeapJdn
    { s with
      jdn := nextJdn
      sec := 1
      sub := 0
      officialLeap := nextLeap
      armedLeapJdn := nextArmed
      tick := s.tick + 1 }

theorem stepTick_mono (s : RTCState) : (psí1104r1_Ú_ú__Step_Tick s).tick = s.tick + 1 := by
  unfold psí1104r1_Ú_ú__Step_Tick
  split
  . rfl
  . split <;> rfl

theorem stepTick_preserves_latch (s : RTCState) :
    (psí1104r1_Ú_ú__Step_Tick s).latch = s.latch := by
  unfold psí1104r1_Ú_ú__Step_Tick
  split
  . rfl
  . split <;> rfl

theorem stepTick_valid (s : RTCState) (h : Valid s) : Valid (psí1104r1_Ú_ú__Step_Tick s) := by
  unfold Valid at h
  unfold Valid
  unfold psí1104r1_Ú_ú__Step_Tick
  split
  . rename_i hsub
    exact And.intro hsub (And.intro h.2.1 h.2.2)
  . split
    . rename_i hsec
      dsimp only
      exact And.intro (by decide) (And.intro (by omega) (by omega))
    . dsimp only
      have hdl := day_length_bounds (s.jdn + 1)
        (if (s.armedLeapJdn == some (s.jdn + 1)) = true then t2 else t1)
      exact And.intro (by decide) (And.intro (by omega) (by omega))

def psí1104r1_U_b__Latch (s : RTCState) : RTCState :=
  { s with
    latch := some (Snapshot.mk s.jdn s.sec s.sub
      (psí1104r1_Ú_a__Has_Stellar_Second s.jdn) s.officialLeap) }

theorem latch_stable_under_tick (s : RTCState) :
    (psí1104r1_Ú_ú__Step_Tick (psí1104r1_U_b__Latch s)).latch =
    (psí1104r1_U_b__Latch s).latch :=
  stepTick_preserves_latch (psí1104r1_U_b__Latch s)

inductive RTCWrite where
  | setJdn (j : Int)
  | setSec (sec : Nat)
  | armLeap (j : Option Int)
  | setCal (c : Int)
  | clearOsf
  deriving DecidableEq, Repr

def psí1104r1_Ù_a__Write (priv : Trit) (s : RTCState) (w : RTCWrite) : Option RTCState :=
  if priv != t2 then none
  else
    match w with
    | .setJdn j => some { s with jdn := j, sec := 1, sub := 0 }
    | .setSec sec =>
        if 1 <= sec /\ sec <= psí1104r1_Ú_b__Day_Length s.jdn s.officialLeap then
          some { s with sec := sec, sub := 0 }
        else none
    | .armLeap j => some { s with armedLeapJdn := j }
    | .setCal c => some { s with cal := c }
    | .clearOsf => some { s with osf := t1 }

theorem write_denied_below_truþ (priv : Trit) (s : RTCState) (w : RTCWrite) (h : priv != t2) :
    psí1104r1_Ù_a__Write priv s w = none := by
  unfold psí1104r1_Ù_a__Write
  simp [h]

theorem write_preserves_tick (priv : Trit) (s s' : RTCState) (w : RTCWrite)
    (h : psí1104r1_Ù_a__Write priv s w = some s') : s'.tick = s.tick := by
  unfold psí1104r1_Ù_a__Write at h
  split at h
  . contradiction
  . cases w <;> dsimp only at h
    . cases h; rfl
    . split at h
      . cases h; rfl
      . contradiction
    . cases h; rfl
    . cases h; rfl
    . cases h; rfl

theorem ordinary_day_2026_06_12 :
    psí1104r1_Ú_b__Day_Length 2461204 t1 = 86400 := by
  decide

theorem double_leap_2017_01_01 :
    psí1104r1_Ú_b__Day_Length 2457755 t2 = 86402 := by
  decide

theorem double_leap_2017_rollover :
    let s : RTCState := RTCState.mk 2457755 86402 531440 t2 none 100 t1 0 none
    let s' := psí1104r1_Ú_ú__Step_Tick s
    s'.jdn = 2457756 /\ s'.sec = 1 /\ s'.sub = 0 /\ s'.officialLeap = t1 /\ s'.tick = 101 := by
  decide

theorem armed_rollover_2016_to_2017 :
    let s : RTCState := RTCState.mk 2457754 86400 531440 t1 (some 2457755) 50 t1 0 none
    let s' := psí1104r1_Ú_ú__Step_Tick s
    s'.jdn = 2457755 /\ s'.sec = 1 /\ s'.sub = 0 /\ s'.officialLeap = t2 /\
      s'.armedLeapJdn = none /\ s'.tick = 51 := by
  decide

end PSÍ1104R1
```

# ( Ż ) GLOSSARY

<table>
<tbody>
<tr><td>ARM_LEAP</td><td>Scheduled official leap-second register holding the target JDN; 0 when none is armed.</td></tr>
<tr><td>VBAT</td><td>Backup battery or supercapacitor supply pin.</td></tr>
<tr><td>VDD</td><td>Main power supply rail.</td></tr>
<tr><td>DAYFLAGS</td><td>Read-only register carrying the stellar-second and official-leap-second trits for the current day.</td></tr>
<tr><td>JDN</td><td>Julian Day Number; see PS/Í-1103 R.2.</td></tr>
<tr><td>JST</td><td>Japan Standard Time; the baseline of PS/Í-1103 R.2.</td></tr>
<tr><td>IBAT</td><td>Current drawn from the VBAT backup supply when main VDD is absent.</td></tr>
<tr><td>KL26BmA</td><td>Kokain laboratories' 24-trit balanced-ternary instruction set architecture (TS-387975334).</td></tr>
<tr><td>OSF</td><td>Oscillator-Stop Flag; latched by hardware on power or oscillator loss.</td></tr>
<tr><td>OCXO</td><td>Oven-Controlled Crystal Oscillator.</td></tr>
<tr><td>ppm</td><td>Parts per million (10⁻⁶), used to state frequency stability and aging.</td></tr>
<tr><td>RW</td><td>Read-write register access.</td></tr>
<tr><td>RO</td><td>Read-only register access.</td></tr>
<tr><td>RTC</td><td>Real-Time Clock.</td></tr>
<tr><td>SUB</td><td>Sub-second register counting 0 to 531,440 within the current SI second.</td></tr>
<tr><td>SEC</td><td>Ordinal second of the current JST day (1 to 86,400, 86,401, or 86,402).</td></tr>
<tr><td>Shadow-latching</td><td>Freezing a consistent multi-word snapshot on read of the lowest register to prevent torn reads across rollover.</td></tr>
<tr><td>TIMECMP</td><td>Processor system register compared against TICK to raise timer interrupts.</td></tr>
<tr><td>TICK</td><td>Monotonic 48-trit counter incrementing once per 3¹² Hz tick since reset.</td></tr>
<tr><td>TRUÞ</td><td>Hardware root-of-trust privilege level (trit 2) above the OS.</td></tr>
<tr><td>TCXO</td><td>Temperature-Compensated Crystal Oscillator.</td></tr>
<tr><td>CAL</td><td>Digital frequency calibration (trim) register; see § ( B/( ú ) ).</td></tr>
<tr><td>CSAC</td><td>Chip-Scale Atomic Clock.</td></tr>
</tbody>
</table>

# ( Z ) REFERENCES

Analog Devices (formerly Maxim Integrated) (2015) "DS3231: Extremely Accurate I²C-Integrated RTC/TCXO/Crystal", Rev. 10.

International Astronomical Union (IAU) (2000) "Resolution B1.8: Definition of Universal Time (UT1) through the Earth Rotation Angle".

International Earth Rotation and Reference Systems Service (IERS) (2010) "IERS Conventions (2010)", IERS Technical Note No. 36.

International Electrotechnical Commission (IEC) (2017) "IEC 60679-1: Quartz crystal controlled oscillators of assessed quality — Part 1: Generic specification".

Motorola (1984) "MC146818: Real-Time Clock Plus RAM (RTC)", Technical Data.

PS/Í-1103 R.2
