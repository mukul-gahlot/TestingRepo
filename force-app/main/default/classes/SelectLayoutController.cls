public class SelectLayoutController {
    public static void AssignLayout(Map<Id, Account> oldRecordMap, List<Account> newAccountRecord) {
        // Create map of RecordType Name → Id
        Map<String, Id> recordTypeNameToIdMap = new Map<String, Id>();
        List<RecordType> recordTypeList = [SELECT Id, Name FROM RecordType WHERE SObjectType = 'Account'];
        for (RecordType rt : recordTypeList) {
            recordTypeNameToIdMap.put(rt.Name, rt.Id);
        }
        
        // Create a map of Account Id → old Rating 
        Map<Id, String> idWithRatingMap = new Map<Id, String>();
        for (Id accId : oldRecordMap.keySet()) {
            Account oldAcc = oldRecordMap.get(accId); 
            idWithRatingMap.put(accId, oldAcc.Rating); 
        }
        
        // Compare new rating vs old, update RecordTypeId if changed
        for (Account accountRecord : newAccountRecord) {
            String oldRating = idWithRatingMap.get(accountRecord.Id);
            
            if (accountRecord.Rating != oldRating) {
                if (accountRecord.Rating == 'Hot') {
                    accountRecord.RecordTypeId = recordTypeNameToIdMap.get('Hot');
                } else {
                    accountRecord.RecordTypeId = recordTypeNameToIdMap.get('Warm - Cold'); 
                }
            }
        }
    }
}