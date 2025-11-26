public class OfferTriggerHandler {
    public static void handleAfterInsert(List<Offer__c> newOffers) {
    
        Set<Id> propertyIds = new Set<Id>();
        for(Offer__c offer : newOffers) {
            propertyIds.add(offer.Property__c);
        }

        List<Offer__c> offersToUpdate = new List<Offer__c>([
            SELECT Id, Is_Highest_Offer__c, Property__c, Offer_Amount__c 
            FROM Offer__c 
            WHERE Property__c IN :propertyIds AND Is_Highest_Offer__c = true
        ]);
        for(Offer__c offer : offersToUpdate) {
            offer.Is_Highest_Offer__c = false;
        }

        Map<Id, Offer__c> highestOffersMap = new Map<Id, Offer__c>();
        for(Offer__c offer : offersToUpdate) {
            highestOffersMap.put(offer.Property__c, offer);

        }

        for(Offer__c offer : newOffers) {
            if(!highestOffersMap.containsKey(offer.Property__c) || 
               offer.Offer_Amount__c > highestOffersMap.get(offer.Property__c).Offer_Amount__c) {
                offer.Is_Highest_Offer__c = true;
                highestOffersMap.put(offer.Property__c, offer);
            }
        }


        offersToUpdate = highestOffersMap.values();
        
        update offersToUpdate;

        
    }
}