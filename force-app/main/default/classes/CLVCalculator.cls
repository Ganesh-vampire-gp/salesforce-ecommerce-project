public class CLVCalculator implements Database.Batchable<sObject> {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Query all Contacts
        return Database.getQueryLocator('SELECT Id FROM Contact');
    }

    public void execute(Database.BatchableContext bc, List<Contact> scope) {
        // 1. Get all Contact Ids in this batch
        Set<Id> contactIds = new Set<Id>();
        for (Contact con : scope) {
            contactIds.add(con.Id);
        }

        // 2. Query SUM of TotalAmount for activated Orders for these Contacts
        //    Assumes a custom lookup field 'Contact__c' on Order object
        Map<Id, Decimal> contactOrderTotals = new Map<Id, Decimal>();
        for (AggregateResult ar : [
            SELECT Contact__c, SUM(TotalAmount) total 
            FROM Order 
            WHERE Status = 'Activated' AND Contact__c IN :contactIds 
            GROUP BY Contact__c
        ]) {
            contactOrderTotals.put((Id)ar.get('Contact__c'), (Decimal)ar.get('total'));
        }

        // 3. Update the CLV_Score__c for each Contact in the batch scope
        List<Contact> contactsToUpdate = new List<Contact>(); // <-- DECLARED ONLY ONCE
        for (Contact con : scope) {
            // If the Contact has orders, use the total. If not, set to 0.
            Decimal totalValue = contactOrderTotals.get(con.Id);
            if (totalValue == null) {
                totalValue = 0;
            }
            con.CLV_Score__c = totalValue;
            contactsToUpdate.add(con);
        }
        
        update contactsToUpdate;
    }

    public void finish(Database.BatchableContext bc) {
        // Optionally send an email notification or execute post-processing logic
        System.debug('Batch CLV calculation finished successfully.');
    }
}