public class PropertyTrigger {
    
    if(trigger.isBefore) {
        if(trigger.isInsert) {
            PropertyTriggerHandler.handleBeforeInsert(trigger.new);
        } 
    } 
}