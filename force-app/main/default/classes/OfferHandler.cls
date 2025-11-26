public  class OfferHandler {
    @AuraEnabled(cacheable=true)
    public static List<Offer__c> fetchOffers(String propertyId) {
        System.debug(propertyId + ' fetched');
        return [SELECT Id,Offer_Amount__c,Status__c FROM Offer__c where Property__c = :propertyId and Status__c ='Draft'];
    }
    @AuraEnabled
    public static void changeStatusToDiscarded(Id offerId) {
        Offer__c offerToUpdate = [SELECT Id, Status__c FROM Offer__c WHERE Id = :offerId LIMIT 1];
        offerToUpdate.Status__c = 'Discarded';
        update offerToUpdate;
    }
    @AuraEnabled
    public static void mergeOffers(Id primaryId,Id duplicateId){
        //copy data from duplicate to primary
        Offer__c primaryOffer = [SELECT Id, Offer_Amount__c,Financing_Type__c, Submission_Date__c FROM Offer__c WHERE Id = :primaryId LIMIT 1];
        Offer__c duplicateOffer = [SELECT Id, Offer_Amount__c, Financing_Type__c, Submission_Date__c FROM Offer__c WHERE Id = :duplicateId LIMIT 1];
        if(duplicateOffer.Financing_Type__c!=null){
            primaryOffer.Financing_Type__c = duplicateOffer.Financing_Type__c;
        }
        if(duplicateOffer.Submission_Date__c!=null){
            primaryOffer.Submission_Date__c = duplicateOffer.Submission_Date__c;
        }
        
        update primaryOffer;

    }
}