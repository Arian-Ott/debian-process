---- MODULE nmprocess ----
EXTENDS TLC, Integers

VARIABLES keySigned, amountAdvocates, 
          confirmedFreetime, confirmedSocialContract,
          applicationState, confirmedSalsa

Init == /\ applicationState = "open"
        /\ amountAdvocates = 0
        /\ confirmedFreetime = 0
        /\ confirmedSocialContract = 0
        /\ confirmedSalsa = 0
        /\ keySigned = 0

SignKey == /\ applicationState = "open"
           /\ keySigned < 5 \* Arbitary value to prevent exploding values
           /\ keySigned' = keySigned + 1
           /\ UNCHANGED <<amountAdvocates, confirmedFreetime, confirmedSocialContract, confirmedSalsa, applicationState>>

CreateSalsa == /\ applicationState = "open"
               /\ confirmedSalsa = 0
               /\ confirmedSalsa' = 1
               /\ UNCHANGED  <<amountAdvocates, confirmedFreetime, confirmedSocialContract, applicationState, keySigned>>

FindAdvocate == /\ applicationState = "open"
                /\ amountAdvocates < 5
                /\ amountAdvocates' = amountAdvocates + 1
                /\ UNCHANGED  <<confirmedSalsa, keySigned, confirmedFreetime, confirmedSocialContract, applicationState>>

ConfirmFreetime == /\ applicationState ="open"
                   /\ confirmedFreetime = 0
                   /\ confirmedFreetime' = 1
                   /\ UNCHANGED <<amountAdvocates, applicationState, confirmedSalsa, keySigned,confirmedSocialContract>>
        

ConfirmSocialContract == /\ applicationState = "open"
                         /\ confirmedSocialContract = 0
                         /\ confirmedSocialContract' = 1
                         /\ UNCHANGED <<applicationState, amountAdvocates, confirmedFreetime, keySigned, confirmedSalsa>>
SubmitApplication == /\ applicationState = "open"
                     /\ amountAdvocates >= 2
                     /\ confirmedFreetime = 1
                     /\ confirmedSocialContract = 1
                     /\ confirmedSalsa = 1
                     /\ keySigned >= 2
                     /\ applicationState' = "submitted"
                     /\ UNCHANGED <<amountAdvocates, confirmedSalsa, keySigned, confirmedFreetime, confirmedSocialContract>>
ApplicationAccepted == /\ applicationState = "submitted"
                       /\ amountAdvocates >= 2
                       /\ confirmedFreetime = 1
                       /\ confirmedSocialContract = 1
                       /\ confirmedSalsa = 1
                       /\ keySigned >= 2
                       /\ applicationState' = "accepted"
                       /\ UNCHANGED <<keySigned, amountAdvocates, confirmedFreetime, confirmedSocialContract, confirmedSalsa>>

Next == \/ SignKey
        \/ ConfirmFreetime
        \/ ConfirmSocialContract
        \/ CreateSalsa
        \/ FindAdvocate
        \/ SubmitApplication
        \/ ApplicationAccepted
        \/ UNCHANGED <<keySigned, amountAdvocates, confirmedFreetime, 
                       confirmedSocialContract, applicationState, confirmedSalsa>>

TypeOK == /\ applicationState = "accepted" => keySigned >= 2
          /\ applicationState = "accepted" => amountAdvocates >= 2
          /\ applicationState = "accepted" => confirmedFreetime = 1
          /\ applicationState = "accepted" => confirmedSocialContract = 1
          /\ applicationState = "accepted" => confirmedSalsa = 1

====