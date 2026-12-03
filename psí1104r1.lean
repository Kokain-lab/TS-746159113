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
