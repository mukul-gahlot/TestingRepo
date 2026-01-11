// Target Org: Cutomization rest api  
@RestResource(urlMapping='/accountmatch/')
global class RestResourceHandler {

    @HttpGet
    global static List<Account> getAccount() {
        // Query and return a list of Account records with ID and Name
        List<Account> accountRecord = [SELECT Id, Name FROM Account];
        return accountRecord;
    }
   
    @HttpPost
    global static account insertAccount() {
         RestRequest req = RestContext.request;
         String requestBody = req.requestBody.toString();

         // Expecting {"accountName":"Salesforce account"}
         Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
         String accName = (String) body.get('accountName');
        account accRecord  = new account();
        accRecord.name = accName;
        insert accRecord;
        return accRecord;
           
        }
   @HttpDelete
    global static void deleteRecord() {
    RestRequest req = RestContext.request;
    String requestBody = req.requestBody.toString();

    Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
    String accName = (String) body.get('accountName');

    // Query for the account(s) with the given name
    List<Account> accountsToDelete = [SELECT Id FROM Account WHERE Name = :accName];

    if (!accountsToDelete.isEmpty()) {
        delete accountsToDelete;
    } else {
        System.debug('Account with name "' + accName + '" not found.');
    }
  }
    @HttpPut
    global static void putRecord(){
        RestRequest req = RestContext.request;
        String requestBody = req.requestBody.toString();
         Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
         String accName = (String) body.get('accountName');
         List<Account> accountsToUpdate = [SELECT Id FROM Account WHERE Name = :accName];
         if (!accountsToUpdate.isEmpty()) {
             account accountRecord = accountsToUpdate[0];
             accountRecord.name = 'Update Throug Integeration';
             update accountRecord;
    } else {
        System.debug('Account with name "' + accName + '" not found.');
    }
        
    }
    @HttpPatch
    global static List<Account> updateAccounts() {
        list<account> accountRecordList = [select id , rating from account];
        for(account accountRecord :accountRecordList ){
            accountRecord.Rating = 'Hot';
            
        }
        update accountRecordList;
        return accountRecordList;
        
    }


        
    }