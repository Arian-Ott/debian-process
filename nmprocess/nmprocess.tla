---- MODULE nmprocess ----
EXTENDS TLC, Integers

VARIABLES keySigned, amountAdvocates, 
          confirmedFreetime, confirmedSocialContract,
          applicationState, confirmedSalsa, confirmedTasksAndSkills,
          amReport, frontDeskChecked

vars == <<keySigned, amountAdvocates, confirmedFreetime, 
          confirmedSocialContract, applicationState, 
          confirmedSalsa, confirmedTasksAndSkills, amReport, frontDeskChecked>>

Init == /\ applicationState = "open"
        /\ amountAdvocates = 0
        /\ confirmedFreetime = 0
        /\ confirmedSocialContract = 0
        /\ confirmedSalsa = 0
        /\ keySigned = 0
        /\ confirmedTasksAndSkills = 0
        /\ amReport = 0
        /\ frontDeskChecked = 0

SignKey == /\ applicationState = "open"
           /\ keySigned < 5 \* Arbitary value to prevent exploding values
           /\ keySigned' = keySigned + 1
           /\ UNCHANGED <<amountAdvocates, confirmedFreetime, confirmedSocialContract, confirmedSalsa, applicationState, confirmedTasksAndSkills, amReport, frontDeskChecked>>

CreateSalsa == /\ applicationState = "open"
               /\ confirmedSalsa = 0
               /\ confirmedSalsa' = 1
               /\ UNCHANGED  <<amountAdvocates, confirmedFreetime, confirmedSocialContract, applicationState, keySigned, confirmedTasksAndSkills, amReport, frontDeskChecked>>

FindAdvocate == /\ applicationState = "open"
                /\ amountAdvocates < 5
                /\ amountAdvocates' = amountAdvocates + 1
                /\ UNCHANGED  <<confirmedSalsa, keySigned, confirmedFreetime, confirmedSocialContract, applicationState, confirmedTasksAndSkills,amReport, frontDeskChecked>>

ConfirmFreetime == /\ applicationState ="open"
                   /\ confirmedFreetime = 0
                   /\ confirmedFreetime' = 1
                   /\ UNCHANGED <<amountAdvocates, applicationState, confirmedSalsa, keySigned,confirmedSocialContract, confirmedTasksAndSkills,amReport, frontDeskChecked>>
        

ConfirmSocialContract == /\ applicationState = "open"
                         /\ confirmedSocialContract = 0
                         /\ confirmedSocialContract' = 1
                         /\ UNCHANGED <<applicationState, amountAdvocates, confirmedFreetime, keySigned, confirmedSalsa, confirmedTasksAndSkills,amReport, frontDeskChecked>>

ConfirmTasksAndSkills == /\ confirmedTasksAndSkills = 0
                         /\ applicationState = "submitted"
                         /\ confirmedTasksAndSkills' = 1
                         /\ applicationState' = "waiting_for_am_report"
                         /\ UNCHANGED <<amountAdvocates, confirmedFreetime, keySigned, confirmedSalsa,confirmedSocialContract,amReport, frontDeskChecked >>

FinishingAMReport == /\ applicationState = "waiting_for_am_report"
                     /\ amReport = 0
                     /\ amReport' = 1
                     /\ applicationState' = "front_desk_check"
                     /\ UNCHANGED <<amountAdvocates, confirmedFreetime,confirmedTasksAndSkills, keySigned, confirmedSalsa,confirmedSocialContract, frontDeskChecked >>

RejectReport == /\ applicationState = "front_desk_check"
                /\ amReport' = 0
                /\ applicationState' = "waiting_for_am_report"
                /\ UNCHANGED <<amountAdvocates, confirmedFreetime,confirmedTasksAndSkills, keySigned, confirmedSalsa,confirmedSocialContract, frontDeskChecked >>

AcceptFrontDesk == /\ applicationState = "front_desk_check"
                   /\ frontDeskChecked = 0
                   /\ frontDeskChecked' = 1
                   /\ applicationState' = "waiting_for_dam"
                   /\ UNCHANGED <<amountAdvocates, confirmedFreetime,confirmedTasksAndSkills, keySigned, confirmedSalsa,confirmedSocialContract, amReport>>



SubmitApplication == /\ applicationState = "open"
                     /\ amountAdvocates >= 2
                     /\ confirmedFreetime = 1
                     /\ confirmedSocialContract = 1
                     /\ confirmedSalsa = 1
                     /\ keySigned >= 2
                     /\ applicationState' = "submitted"
                     /\ UNCHANGED <<amountAdvocates, confirmedSalsa, keySigned, confirmedFreetime, confirmedSocialContract, confirmedTasksAndSkills,amReport, frontDeskChecked>>

DAMReject == /\ applicationState = "waiting_for_dam"
             /\ \/ keySigned < 2
                \/ confirmedSocialContract = 0
                \/ confirmedTasksAndSkills = 0
             /\ applicationState' = "rejected"
             /\ UNCHANGED <<keySigned, amountAdvocates, confirmedFreetime, 
                        confirmedSocialContract, confirmedSalsa, 
                        confirmedTasksAndSkills, amReport, frontDeskChecked>>

ApplicationAccepted == /\ applicationState = "waiting_for_dam"
                       /\ amountAdvocates >= 2
                       /\ confirmedFreetime = 1
                       /\ confirmedSocialContract = 1
                       /\ confirmedSalsa = 1
                       /\ keySigned >= 2
                       /\ confirmedTasksAndSkills = 1
                       /\ frontDeskChecked = 1
                       /\ applicationState' = "accepted"
                       /\ UNCHANGED <<keySigned, amountAdvocates, confirmedFreetime, confirmedSocialContract, confirmedSalsa, confirmedTasksAndSkills,amReport, frontDeskChecked>>



Next == \/ SignKey
        \/ ConfirmFreetime
        \/ ConfirmSocialContract
        \/ CreateSalsa
        \/ FindAdvocate
        \/ SubmitApplication
        \/ ApplicationAccepted
        \/ ConfirmTasksAndSkills
        \/ FinishingAMReport
        \/ RejectReport
        \/ AcceptFrontDesk
        \/ DAMReject
        \/ UNCHANGED <<keySigned, amountAdvocates, confirmedFreetime, 
                       confirmedSocialContract, applicationState, confirmedSalsa, confirmedTasksAndSkills, amReport, frontDeskChecked>>

TypeOK == /\ applicationState = "accepted" => keySigned >= 2
          /\ applicationState = "accepted" => amountAdvocates >= 2
          /\ applicationState = "accepted" => confirmedFreetime = 1
          /\ applicationState = "accepted" => confirmedSocialContract = 1
          /\ applicationState = "accepted" => confirmedSalsa = 1
          /\ applicationState = "accepted" => confirmedTasksAndSkills = 1
          /\ applicationState = "accepted" => frontDeskChecked = 1
          /\ applicationState = "front_desk_check" => amReport = 1
          /\ applicationState = "front_desk_check" => confirmedTasksAndSkills = 1


====