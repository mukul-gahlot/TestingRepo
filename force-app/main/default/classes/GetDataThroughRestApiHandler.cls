@RestResource(urlMapping='/accountmatchaccount/')
global with sharing class GetDataThroughRestApiHandler {

    @HttpGet
    global static void doGet() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        List<Account> accountRecordList = [SELECT Id, Name FROM Account];
        Map<Id, String> accountNameWithIdMap = new Map<Id, String>();

        for (Account accRecord : accountRecordList) {
            accountNameWithIdMap.put(accRecord.Id, accRecord.Name);
        }
         System.debug(accountNameWithIdMap);
        // Serialize the map directly to JSON
        String jsonData = JSON.serialize(accountNameWithIdMap);
        System.debug(jsonData);
        //Map<String, object> getAccountRecordMap = (Map<string, object>) JSON.deserializeUntyped(jsonData);
        //System.debug(getAccountRecordMap);
        
        res.responseBody = Blob.valueOf(jsonData);
       
        res.statusCode = 200;
    }
    @HttpPost
    global static void accessRecord() {
    RestRequest request = RestContext.request;
    RestResponse response = RestContext.response;

    // Deserialize the JSON body correctly
    String requestBody = request.requestBody.toString();
    Map<String, Object> getAccountRecordMap = (Map<String, Object>) JSON.deserializeUntyped(requestBody);

    System.debug('Received Account Records:');
    
    // Loop through the map and display key-value pairs
    for (String accountId : getAccountRecordMap.keySet()) {
        String accountName = (String) getAccountRecordMap.get(accountId);
        System.debug('Account ID: ' + accountId + ' | Account Name: ' + accountName);
    }
}

}