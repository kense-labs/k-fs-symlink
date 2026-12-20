---- MODULE Contract ----
\* sync: 2ad4bda71d545cc4bb603f8d23c2355365263c10
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@2ad4bda
\* anchor accepted: verification/model.k:5@2ad4bda
\* anchor post: verification/model.k:5@2ad4bda
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4,5,7,8,9,10,13,14,15,19,20}
Observed == {1,2,3,4,5,7,8,9,10,13,14,15,19,20}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@2ad4bda
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
