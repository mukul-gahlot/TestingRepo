trigger OppurtunityTrigger on Opportunity (before insert) {
    OppurtunityRecordCreationHandler.OppurtunityRecordCreation(Trigger.new);
    
    

}