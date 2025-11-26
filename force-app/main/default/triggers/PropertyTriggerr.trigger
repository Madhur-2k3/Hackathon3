trigger PropertyTriggerr on Property__c (before insert,after insert) {
    if(trigger.isInsert && trigger.isBefore){
        PropertyTriggerHandler.handleBeforeInsert(trigger.new);
    }
    if(trigger.isInsert && trigger.isAfter){
        PropertyTriggerHandler.HandleAfterInsert(trigger.new);
    }
}