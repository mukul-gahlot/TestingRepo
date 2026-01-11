public with sharing class DynamicTableController {
    public class RecordWrapper {
        @AuraEnabled public Account accountRecord;
        @AuraEnabled public List<Contact> contactRecord;
        @AuraEnabled public List<Opportunity> opportunityRecord;
    }
    @AuraEnabled(cacheable=true)
    public static RecordWrapper getRecordDetails(string recordId) {
        RecordWrapper wrapper = new RecordWrapper();

        // Query Account + related contacts + opportunities
        Account acc = [
            SELECT Id, Name, Rating,
                   (SELECT Id, LastName, AccountId FROM Contacts),
                   (SELECT Id, Name, AccountId FROM Opportunities)
            FROM Account
            WHERE Id = :recordId
            LIMIT 1
        ];

        wrapper.accountRecord = acc;
        wrapper.contactRecord = acc.Contacts;
        wrapper.opportunityRecord = acc.Opportunities;

        return wrapper;
    }
}