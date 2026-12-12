/-
Prepared audit driver; not executed by its author.

Source: internal commit 54ab74cfc5c3b905f36efe60740b3f5531fe7d42.
The first eleven targets are the non-structure entries of
MODEL_STORE_54AB_INVENTORY.json.  The exact pooled achiever's correctness
theorem is an additional substantive audit target requested by the reviewer.

Run only in the recovered project's prepared Lean 4.31 environment once
the original imports have built.  This file adds no axioms or proofs and
does not alter any source declaration.
-/
import TLT_Proofs.ModelStore.Machine.Characterization
import TLT_Proofs.ModelStore.Machine.WidthLawSatellites

set_option pp.universes false

-- Original inventory: eleven non-structure targets.
#check TLT.TemperedDesignLaw.modelStore_characterized
#print axioms TLT.TemperedDesignLaw.modelStore_characterized

#check TLT.TemperedDesignLaw.fitSet_settles
#print axioms TLT.TemperedDesignLaw.fitSet_settles

#check TLT.TemperedDesignLaw.dials_settle
#print axioms TLT.TemperedDesignLaw.dials_settle

#check TLT.TemperedDesignLaw.abduce_settles
#print axioms TLT.TemperedDesignLaw.abduce_settles

#check TLT.TemperedDesignLaw.ReflectiveTower.pooledIndex_isLeast
#print axioms TLT.TemperedDesignLaw.ReflectiveTower.pooledIndex_isLeast

#check TLT.TemperedDesignLaw.mindChanges_le_length
#print axioms TLT.TemperedDesignLaw.mindChanges_le_length

#check TLT.TemperedDesignLaw.mindChanges_killEnum
#print axioms TLT.TemperedDesignLaw.mindChanges_killEnum

#check TLT.TemperedDesignLaw.abduce_gold_identifies
#print axioms TLT.TemperedDesignLaw.abduce_gold_identifies

#check TLT.TemperedDesignLaw.settlingTime
#print axioms TLT.TemperedDesignLaw.settlingTime

#check TLT.TemperedDesignLaw.limitAbduce_gold
#print axioms TLT.TemperedDesignLaw.limitAbduce_gold

#check TLT.TemperedDesignLaw.limit_event_not_prefixDetermined
#print axioms TLT.TemperedDesignLaw.limit_event_not_prefixDetermined

-- Additional attaining construction: correctness under completeness.
#check TLT.TemperedDesignLaw.ReflectiveTower.pooledBehavior_killUnionExact
#print axioms TLT.TemperedDesignLaw.ReflectiveTower.pooledBehavior_killUnionExact

-- Print the premises/interfaces that an axiom list alone does not expose.
#print TLT.TemperedDesignLaw.StoreCharacterization
#print TLT.TemperedDesignLaw.ReflectiveTower.PooledCode
#print TLT.TemperedDesignLaw.settlingTime
