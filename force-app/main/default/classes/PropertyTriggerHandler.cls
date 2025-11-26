public  class PropertyTriggerHandler {
    public static void handleBeforeInsert(List<Property__c> newProperties) {
        for(Property__c prop : newProperties) {       
                prop.Status__c = 'Draft';        
	      }
    }
    public static void handleAfterInsert(List<Property__c> newProperties) {

        List<Task> tasksToInsert = new List<Task>();  
        for (Property__c p : newProperties) {

            
        Task t1 = new Task();
        t1.Subject = 'Capture Latest Property Photographs';
        t1.Description = 'Upload recent photographs of the property.';
        t1.WhoId = p.Listed_By__c;
        t1.WhatId = p.Id;
        t1.Status = 'Not Started';
        t1.ActivityDate = Date.today().addDays(2);
        tasksToInsert.add(t1);

        Task t2 = new Task();
        t2.Subject = 'Update Property Address';
        t2.Description = 'Verify and update the accurate property address.';
        t2.WhoId = p.Listed_By__c;
        t2.WhatId = p.Id;
        t2.Status = 'Not Started';
        t2.ActivityDate = Date.today().addDays(2);
        tasksToInsert.add(t2);
    }
        if(!tasksToInsert.isEmpty()){
            insert tasksToInsert;
        }
    
    }
}