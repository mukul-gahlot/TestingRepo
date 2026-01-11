public class check_permission{
    // Static method to process the JSON string
    public static void processString() {
        String jsonString = '{"Account": {"Name" : "Mukulsalesforce102", "Website": "mukulwww.com", "Contacts": [{"FirstName": "John" ,"LastName": "Sohan"}, {"FirstName": "Steve", "LastName": "Smith"}, {"FirstName": "Emma", "LastName": "Johnson"}, {"FirstName": "Mike", "LastName": "Tyson"}]}}';

        try {
            // Convert JSON string to a Map of Objects
            Map<String, Object> jsonData = (Map<String, Object>) JSON.deserializeUntyped(jsonString);
            System.debug('Parsed JSON: ' + jsonData);

            Map<String, Id> parentIds = new Map<String, Id>(); // Store parent record IDs

            // Iterate through the JSON keys (object names)
            for (String objectName : jsonData.keySet()) {
                if (!Schema.getGlobalDescribe().containsKey(objectName)) {
                    System.debug('Error: Object ' + objectName + ' does not exist.');
                    continue; // Skip invalid objects
                }

                Schema.SObjectType sObjectType = Schema.getGlobalDescribe().get(objectName);
                
                
                if (!sObjectType.getDescribe().isCreateable()) {
                    System.debug('Error: User does not have permission to create ' + objectName);
                    continue; // Skip if the user lacks permission
                }

                System.debug('Processing Object: ' + objectName);
                Object objData = jsonData.get(objectName);
                
                if (objData instanceof Map<String, Object>) {
                    Map<String, Object> fieldData = (Map<String, Object>) objData;
                    SObject record = sObjectType.newSObject();
                    Map<String, Schema.SObjectField> fieldMap = sObjectType.getDescribe().fields.getMap();

                   
                    for (String fieldName : fieldData.keySet()) {
                        if (fieldMap.containsKey(fieldName) && fieldMap.get(fieldName).getDescribe().isCreateable()) {
                            record.put(fieldName, fieldData.get(fieldName));
                        } else {
                            System.debug('Error: User does not have permission to set ' + fieldName);
                        }
                    }

                    // Insert parent record
                    insert record;
                    System.debug('Inserted Parent Record: ' + record);
                    parentIds.put(objectName, record.Id);

                    // Process related records
                    for (String fieldName : fieldData.keySet()) {
                        Object relatedData = fieldData.get(fieldName);
                        if (relatedData instanceof List<Object>) {
                            processChildRecords(sObjectType, record.Id, fieldName, (List<Object>) relatedData);
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
    }

    // Method to process child records with security checks
    public static void processChildRecords(Schema.SObjectType parentType, Id parentId, String fieldName, List<Object> childRecords) {
        try {
            Schema.SObjectType childType = null;
            String parentFieldName = '';

            for (Schema.ChildRelationship childRel : parentType.getDescribe().getChildRelationships()) {
                if (childRel.getRelationshipName() != null && childRel.getRelationshipName().toLowerCase() == fieldName.toLowerCase()) {
                    childType = Schema.getGlobalDescribe().get(String.valueOf(childRel.getChildSObject()));
                    parentFieldName = String.valueOf(childRel.getField().getDescribe().getName()); 
                    break;
                }
            }

            if (childType == null || parentFieldName == '') {
                System.debug('Error: No valid child relationship found for ' + fieldName);
                return;
            }

            // 🔴 Check Object-Level Security for Child Records
            if (!childType.getDescribe().isCreateable()) {
                System.debug('Error: User does not have permission to create child records for ' + fieldName);
                return; // Skip child records if not permitted
            }

            List<SObject> childSObjects = new List<SObject>();
            for (Object childData : childRecords) {
                if (childData instanceof Map<String, Object>) {
                    Map<String, Object> childFieldData = (Map<String, Object>) childData;
                    SObject childRecord = childType.newSObject();
                    childRecord.put(parentFieldName, parentId);

                    // 🔴 Check Field-Level Security (FLS) for Child Records
                    Map<String, Schema.SObjectField> childFieldMap = childType.getDescribe().fields.getMap();
                    for (String field : childFieldData.keySet()) {
                        if (childFieldMap.containsKey(field) && childFieldMap.get(field).getDescribe().isCreateable()) {
                            childRecord.put(field, childFieldData.get(field));
                        } else {
                            System.debug('Error: User does not have permission to set ' + field);
                        }
                    }

                    childSObjects.add(childRecord);
                }
            }

            // Insert child records
            if (!childSObjects.isEmpty()) {
                insert childSObjects;
                System.debug('Inserted Child Records: ' + childSObjects);
            }
        } catch (Exception e) {
            System.debug('Error in processing child records: ' + e.getMessage());
        }
    }
}
//public class UpdatePreviousDateForAllAccounts {
  //  public static void run() {
        // Get all Account Ids
    //    List<Id> accountIds = new List<Id>();
      //  for (Account acc : [SELECT Id FROM Account]) {
        //    accountIds.add(acc.Id);
       // }

        // Map to hold AccountId → first Hot Date
        //Map<Id, Date> accountToHotDateMap = new Map<Id, Date>();

        // Query AccountHistory for Rating changes to 'Hot'
        //List<AccountHistory> historyRecords = [
        //    SELECT AccountId, Field, OldValue, NewValue, CreatedDate
          //  FROM AccountHistory
          //  WHERE AccountId IN :accountIds
            //  AND Field = 'Rating'
             // AND NewValue = 'Hot'
            //ORDER BY CreatedDate ASC
        //];

        // Find first occurrence of 'Hot' for each account
        //for (AccountHistory hist : historyRecords) {
        //    if (!accountToHotDateMap.containsKey(hist.AccountId)) {
          //      accountToHotDateMap.put(hist.AccountId, hist.CreatedDate.date());
           // }
        //}

        // Prepare list of Accounts to update
        //List<Account> accountsToUpdate = new List<Account>();
        //for (Id accId : accountIds) {
          //  if (accountToHotDateMap.containsKey(accId)) {
            //    accountsToUpdate.add(new Account(
              //      Id = accId,
                //    Previous_Date__c = accountToHotDateMap.get(accId)
                //));
            //} else {
                // Explicitly clear Previous_Date__c if never Hot
              //  accountsToUpdate.add(new Account(
                //    Id = accId,
                  //  Previous_Date__c = null
               // ));
            //}
        //}

        // Perform update
        //if (!accountsToUpdate.isEmpty()) {
          //  update accountsToUpdate;
        //}
    //}
//}
//
//
//----------------------------------------------------------------------
//target org api code 
//@restResource(urlmapping = '/account/*')
//global class salesforceAcessforIntegration{
//      @HTTPGET
//      global static List<account> getaccounts(){
    //    return [select id , name from account];
    //   @HttpPost
    //   global static account createaccount(string accountName)
    //   account acc = new account();
    //   acc.name = accountName;
    //   insert acc;
    //   return acc;
//}
//}
//--------------------------------------------------------------------
//source code integration 
//@future(callout = True)
//public static void getDetail(){
    // HTTPRequest req  = new HTTPRequest();
     // req.setEndPoint('callout:MukulGahlot/services/apexrest/account/*');
     // req.setHeader('content - Type' ,'application/json;charset-utf-8');
     // req.setHeader('accept','application/json');
     // req.setMethod('GET');
     // HTTP http = new HTTP();
     // httpresponse response = http.send(request);


//}
////@future(callout = True)
//public static void createaccount(){
    // HTTPRequest req  = new HTTPRequest();
     // req.setEndPoint('callout:MukulGahlot/services/apexrest/account/*');
     // req.setHeader('content - Type' ,'application/json;charset-utf-8');
     // req.setHeader('accept','application/json');
    // req.setBody('{accountName ':'Salesforce account'})
     // req.setMethod('POST');
     // HTTP http = new HTTP();
     // httpresponse response = http.send(request);


//}
//Source code 
/*public class DocumentTransferService {
    @future(callout=true)
    public static void sendFiles(Map<String, Id> accountNameWithDocumentIdMap) {
        Set<Id> contentDocumentSet = new Set<Id>();
        Map<Id, String> documentIdWithAccountName = new Map<Id, String>();

        for (String accountName : accountNameWithDocumentIdMap.keySet()) {
            Id contentDocumentId = accountNameWithDocumentIdMap.get(accountName);
            contentDocumentSet.add(contentDocumentId);
            documentIdWithAccountName.put(contentDocumentId, accountName);
        }

        List<ContentVersion> contentVersionList = [
            SELECT Id, ContentDocumentId, Title, FileExtension, IsLatest, VersionData, CreatedDate 
            FROM ContentVersion 
            WHERE ContentDocumentId IN :contentDocumentSet AND IsLatest = true
        ];

        List<Map<String, String>> listCsvBodyWithName = new List<Map<String, String>>();

        for (ContentVersion cv : contentVersionList) {
            String accountName = documentIdWithAccountName.get(cv.ContentDocumentId);
            String base64Body = EncodingUtil.base64Encode(cv.VersionData);

            Map<String, String> requestBody = new Map<String, String>{
                'base64Data'  => base64Body,
                'fileName'    => cv.Title,
                'accountName' => accountName
            };
            listCsvBodyWithName.add(requestBody);
        }

        if (!listCsvBodyWithName.isEmpty()) {
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:Library_handler/services/apexrest/account/');
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setBody(JSON.serialize(listCsvBodyWithName));

            Http http = new Http();
            try {
                HttpResponse response = http.send(request);
                if (response.getStatusCode() != 200) {
                    System.debug('Error during transfer: ' + response.getBody());
                } else {
                    System.debug('Transfer success: ' + response.getBody());
                }
            } catch (Exception e) {
                System.debug('Exception during callout: ' + e.getMessage());
            }
        }
    }
}
*/

//Target Source 
/*@RestResource(urlMapping='/account/*')
global class DocumentUploadService {
    @HttpPost
    global static void uploadFiles() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        try {
            String body = req.requestBody.toString();
            List<Object> records = (List<Object>) JSON.deserializeUntyped(body);

            Set<String> accountNames = new Set<String>();
            for (Object obj : records) {
                Map<String, Object> fileData = (Map<String, Object>) obj;
                accountNames.add((String) fileData.get('accountName'));
            }

            // Fetch or create accounts
            Map<String, Id> accountNameToIdMap = new Map<String, Id>();
            List<Account> existingAccounts = [SELECT Id, Name FROM Account WHERE Name IN :accountNames];

            for (Account acc : existingAccounts) {
                accountNameToIdMap.put(acc.Name, acc.Id);
            }

            for (Object obj : records) {
                Map<String, Object> fileData = (Map<String, Object>) obj;

                String base64Data = (String) fileData.get('base64Data');
                String fileName = (String) fileData.get('fileName');
                String accountName = (String) fileData.get('accountName');

                Id accountId;
                if (accountNameToIdMap.containsKey(accountName)) {
                    accountId = accountNameToIdMap.get(accountName);
                } else {
                    Account newAcc = new Account(Name = accountName);
                    insert newAcc;
                    accountId = newAcc.Id;
                    accountNameToIdMap.put(accountName, accountId);
                }

                ContentVersion cv = new ContentVersion();
                cv.Title = fileName;
                cv.PathOnClient = '/' + fileName;
                cv.VersionData = EncodingUtil.base64Decode(base64Data);
                cv.FirstPublishLocationId = accountId;
                insert cv;
            }

            res.statusCode = 200;
            res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, String>{
                'message' => 'Documents uploaded successfully',
                'status'  => 'success'
            }));
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(new Map<String, String>{
                'message' => 'Error: ' + e.getMessage(),
                'status'  => 'error'
            }));
        }
    }
}
*/

//==================================================================================================Debug Sorce Code 
//log for source code 
/*public class DocumentTransferService {
    @future(callout=true)
    public static void sendFiles(Map<String, Id> accountNameWithDocumentIdMap) {
        System.debug('### sendFiles called with accountNameWithDocumentIdMap: ' + accountNameWithDocumentIdMap);

        Set<Id> contentDocumentSet = new Set<Id>();
        Map<Id, String> documentIdWithAccountName = new Map<Id, String>();

        for (String accountName : accountNameWithDocumentIdMap.keySet()) {
            Id contentDocumentId = accountNameWithDocumentIdMap.get(accountName);
            contentDocumentSet.add(contentDocumentId);
            documentIdWithAccountName.put(contentDocumentId, accountName);
        }
        System.debug('### contentDocumentSet: ' + contentDocumentSet);
        System.debug('### documentIdWithAccountName: ' + documentIdWithAccountName);

        List<ContentVersion> contentVersionList = [
            SELECT Id, ContentDocumentId, Title, FileExtension, IsLatest, VersionData, CreatedDate 
            FROM ContentVersion 
            WHERE ContentDocumentId IN :contentDocumentSet AND IsLatest = true
        ];

        System.debug('### Fetched ContentVersions: ' + contentVersionList.size());

        List<Map<String, String>> listCsvBodyWithName = new List<Map<String, String>>();

        for (ContentVersion cv : contentVersionList) {
            String accountName = documentIdWithAccountName.get(cv.ContentDocumentId);
            System.debug('Processing ContentVersion Id: ' + cv.Id + ', Title: ' + cv.Title + ', AccountName: ' + accountName);

            // Important: Check if VersionData blob is null or empty
            if (cv.VersionData == null) {
                System.debug('Warning: VersionData is null for ContentVersion Id: ' + cv.Id);
                continue;
            }
            if (cv.VersionData.size() == 0) {
                System.debug('Warning: VersionData is empty for ContentVersion Id: ' + cv.Id);
                continue;
            }

            String base64Body = EncodingUtil.base64Encode(cv.VersionData);
            System.debug('Base64 encoded length for ' + cv.Title + ': ' + base64Body.length());

            Map<String, String> requestBody = new Map<String, String>{
                'base64Data'  => base64Body,
                'fileName'    => cv.Title,
                'accountName' => accountName
            };
            listCsvBodyWithName.add(requestBody);
        }

        System.debug('### Total files to send: ' + listCsvBodyWithName.size());

        if (!listCsvBodyWithName.isEmpty()) {
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:Library_handler/services/apexrest/account/');
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            String serializedBody = JSON.serialize(listCsvBodyWithName);
            System.debug('Serialized request body length: ' + serializedBody.length());
            request.setBody(serializedBody);

            Http http = new Http();
            try {
                HttpResponse response = http.send(request);
                System.debug('### HTTP response status: ' + response.getStatusCode());
                System.debug('### HTTP response body: ' + response.getBody());
            } catch (Exception e) {
                System.debug('### Exception during callout: ' + e.getMessage());
            }
        } else {
            System.debug('### No files to send');
        }
    }
}
*/

//*********************************************************************
//log for target org 
/*@RestResource(urlMapping='/account/*')
global class DocumentUploadService {
    @HttpPost
    global static void uploadFiles() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        System.debug('### UploadFiles called');
        try {
            String body = req.requestBody.toString();
            System.debug('### Received request body length: ' + body.length());
            System.debug('### Request body: ' + body);

            List<Object> records = (List<Object>) JSON.deserializeUntyped(body);
            System.debug('### Parsed records count: ' + records.size());

            // Step 1: Collect unique account names
            Set<String> accountNames = new Set<String>();
            for (Object obj : records) {
                Map<String, Object> record = (Map<String, Object>) obj;
                accountNames.add((String) record.get('accountName'));
            }
            System.debug('### Unique account names: ' + accountNames);

            // Step 2: Query existing accounts
            Map<String, Id> accountNameToIdMap = new Map<String, Id>();
            for (Account acc : [SELECT Id, Name FROM Account WHERE Name IN :accountNames]) {
                accountNameToIdMap.put(acc.Name, acc.Id);
            }
            System.debug('### Found existing accounts: ' + accountNameToIdMap);

            // Step 3: Create missing accounts
            List<Account> accountsToInsert = new List<Account>();
            for (String accName : accountNames) {
                if (!accountNameToIdMap.containsKey(accName)) {
                    accountsToInsert.add(new Account(Name = accName));
                }
            }
            if (!accountsToInsert.isEmpty()) {
                insert accountsToInsert;
                System.debug('### Inserted new accounts: ' + accountsToInsert);

                for (Account acc : accountsToInsert) {
                    accountNameToIdMap.put(acc.Name, acc.Id);
                }
            }

            // Step 4: Query ContentDocumentLinks for all accounts
            Set<Id> accountIds = new Set<Id>(accountNameToIdMap.values());
            Map<Id, Map<String, Id>> accountToTitleToDocIdMap = new Map<Id, Map<String, Id>>();
            for (ContentDocumentLink link : [
                SELECT ContentDocumentId, LinkedEntityId,
                       ContentDocument.LatestPublishedVersion.Title
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN :accountIds
            ]) {
                Id accId = link.LinkedEntityId;
                String title = link.ContentDocument.LatestPublishedVersion.Title;
                if (!accountToTitleToDocIdMap.containsKey(accId)) {
                    accountToTitleToDocIdMap.put(accId, new Map<String, Id>());
                }
                accountToTitleToDocIdMap.get(accId).put(title, link.ContentDocumentId);
            }
            System.debug('### Existing ContentDocument map: ' + accountToTitleToDocIdMap);

            // Step 5: Process each file record
            for (Object obj : records) {
                Map<String, Object> record = (Map<String, Object>) obj;
                String base64Data = (String) record.get('base64Data');
                String fileName = (String) record.get('fileName');
                String accountName = (String) record.get('accountName');

                System.debug('--- Processing file: ' + fileName + ', accountName: ' + accountName + ', base64 length: ' + (base64Data != null ? base64Data.length() : 'null'));

                if (base64Data == null || base64Data.trim() == '') {
                    System.debug('Warning: base64Data is null or empty for file ' + fileName);
                    continue;
                }

                Id accountId = accountNameToIdMap.get(accountName);

                if (accountId == null) {
                    System.debug('Warning: AccountId is null for accountName ' + accountName);
                    continue;
                }

                // Check if document already exists for this account and file name
                Id existingDocId = null;
                if (accountToTitleToDocIdMap.containsKey(accountId)) {
                    Map<String, Id> titleMap = accountToTitleToDocIdMap.get(accountId);
                    if (titleMap.containsKey(fileName)) {
                        existingDocId = titleMap.get(fileName);
                        System.debug('Existing document found for file: ' + fileName + ', docId: ' + existingDocId);
                    }
                }

                ContentVersion newVersion = new ContentVersion();
                newVersion.Title = fileName;
                newVersion.PathOnClient = '/' + fileName;
                newVersion.VersionData = EncodingUtil.base64Decode(base64Data);

                if (existingDocId != null) {
                    newVersion.ContentDocumentId = existingDocId;
                    System.debug('Uploading new version for existing ContentDocumentId: ' + existingDocId);
                } else {
                    newVersion.FirstPublishLocationId = accountId;
                    System.debug('Uploading new document for AccountId: ' + accountId);
                }

                insert newVersion;
                System.debug('Inserted ContentVersion with Id: ' + newVersion.Id);
            }

            res.statusCode = 200;
            res.responseBody = Blob.valueOf('Documents uploaded or updated successfully.');
        } catch (Exception e) {
            System.debug('Upload Error: ' + e.getMessage());
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('Error: ' + e.getMessage());
        }
    }
}
*/

//Working Code ===================================================================================Source Code 
/*public class DocumentTransferService {
    @future(callout=true)
    public static void sendFiles(Map<String, Id> accountNameWithDocumentIdMap) {
        Set<Id> contentDocumentSet = new Set<Id>();
        Map<Id, String> documentIdWithAccountName = new Map<Id, String>();

        // Prepare sets and maps
        for (String accountName : accountNameWithDocumentIdMap.keySet()) {
            Id contentDocumentId = accountNameWithDocumentIdMap.get(accountName);
            contentDocumentSet.add(contentDocumentId);
            documentIdWithAccountName.put(contentDocumentId, accountName);
        }

        // Query latest content versions
        List<ContentVersion> contentVersionList = [
            SELECT Id, ContentDocumentId, Title, FileExtension, IsLatest, VersionData
            FROM ContentVersion
            WHERE ContentDocumentId IN :contentDocumentSet AND IsLatest = true
        ];

        // Build list of file data
        List<Map<String, String>> listCsvBodyWithName = new List<Map<String, String>>();
        for (ContentVersion cv : contentVersionList) {
            String accountName = documentIdWithAccountName.get(cv.ContentDocumentId);
            String base64Body = EncodingUtil.base64Encode(cv.VersionData);

            Map<String, String> requestBody = new Map<String, String>{
                'base64Data'  => base64Body,
                'fileName'    => cv.Title,
                'accountName' => accountName
            };
            listCsvBodyWithName.add(requestBody);
        }

        // Send HTTP callout
        if (!listCsvBodyWithName.isEmpty()) {
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:Library_handler/services/apexrest/account/');
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setBody(JSON.serialize(listCsvBodyWithName));

            Http http = new Http();
            try {
                HttpResponse response = http.send(request);
                if (response.getStatusCode() != 200) {
                    System.debug('Error during transfer: ' + response.getBody());
                } else {
                    System.debug('Transfer success: ' + response.getBody());
                }
            } catch (Exception e) {
                System.debug('Exception during callout: ' + e.getMessage());
            }
        }
    }
}
*/

// Insert Code///////////////////////////////////////////////////////////////// - insert code 
/*List<ContentDocumentLink> existingCsvLinksForSendFiles = [SELECT ContentDocumentId, LinkedEntityId 
                                                          FROM ContentDocumentLink 
                                                          WHERE LinkedEntityId IN :accountIdSet]; 
                List<Account> accountRecordList = [select id , name from account where id in : accountIdSet];
                Map<Id , String> accountNamewithIdmap = new Map<Id , String>();
                for(account accountId : accountRecordList){
                    accountNamewithIdmap.put(accountId.Id , accountId.Name);
                }
                Map<String , Id> recordNamewithDocumentId = new  Map<String , Id>();
                for(ContentDocumentLink documentIdLink  : existingCsvLinksForSendFiles){
                    id documentLinkedEntityId = documentIdLink.LinkedEntityId;
                    String accountName = accountNamewithIdmap.get(documentLinkedEntityId);
                    recordNamewithDocumentId.put(accountName ,documentIdLink.ContentDocumentId);
                        
               System.debug(recordNamewithDocumentId);
               DocumentTransferService.sendFiles(recordNamewithDocumentId );
            }   
            
        } 
        }catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
    }
} 
*/





//=====================================================
//====================================================================
//====================================================================================
/*public class GoogleDriveUploadFileUniversal {
    @future(callout=true)
    public static void uploadFilesToDrive(Set<Id> linkedEntityIds) {
        System.debug('linkedEntityIds: ' + linkedEntityIds);

        // Step 1: Get ContentDocumentLinks
        List<ContentDocumentLink> docLinks = [
            SELECT ContentDocumentId, LinkedEntityId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :linkedEntityIds
        ];

        Set<Id> docIds = new Set<Id>();
        Map<Id, Id> contentDocToLinkedEntity = new Map<Id, Id>();
        for (ContentDocumentLink link : docLinks) {
            docIds.add(link.ContentDocumentId);
            contentDocToLinkedEntity.put(link.ContentDocumentId, link.LinkedEntityId);
        }

        // Step 2: Get Latest ContentVersion for each ContentDocumentId
        List<ContentVersion> latestVersions = [
            SELECT Id, ContentDocumentId, VersionData, Title
            FROM ContentVersion
            WHERE ContentDocumentId IN :docIds AND IsLatest = true
        ];

        // Step 3: Dynamically build names from related records
        Map<Id, String> recordNames = new Map<Id, String>();
        Map<String, Set<Id>> objectTypeToIdsMap = new Map<String, Set<Id>>();

        for (Id recordId : linkedEntityIds) {
            String objectType = recordId.getSObjectType().getDescribe().getName();
            if (!objectTypeToIdsMap.containsKey(objectType)) {
                objectTypeToIdsMap.put(objectType, new Set<Id>());
            }
            objectTypeToIdsMap.get(objectType).add(recordId);
        }

        for (String objectType : objectTypeToIdsMap.keySet()) {
            Set<Id> ids = objectTypeToIdsMap.get(objectType);
            List<String> possibleFields = new List<String>{'Name', 'Subject', 'Title'};
            Map<String, Schema.SObjectField> fieldMap = Schema.getGlobalDescribe().get(objectType).getDescribe().fields.getMap();

            String selectedField;
            for (String field : possibleFields) {
                if (fieldMap.containsKey(field)) {
                    selectedField = field;
                    break;
                }
            }
            if (selectedField == null) continue;

            String soql = 'SELECT Id, ' + selectedField + ' FROM ' + objectType + ' WHERE Id IN :ids';
            List<SObject> records = Database.query(soql);
            for (SObject rec : records) {
                String title = (String)rec.get(selectedField);
                recordNames.put((Id)rec.get('Id'), title);
            }
        }

        // Step 4: Upload to Google Drive
        Http http = new Http();
        for (ContentVersion cv : latestVersions) {
            Id linkedId = contentDocToLinkedEntity.get(cv.ContentDocumentId);
            if (linkedId == null) continue;

            String title = recordNames.containsKey(linkedId) ? recordNames.get(linkedId) : 'Unknown';
            String fileMetadata = '{"name": "' + title + ' - ' + cv.Title + '"}';
            String boundary = '----WebKitFormBoundary7MA4YWxkTrZu0gk';

            String body = '--' + boundary + '\r\n' +
                'Content-Disposition: form-data; name="metadata"; filename="metadata.json"\r\n' +
                'Content-Type: application/json\r\n\r\n' +
                fileMetadata + '\r\n' +
                '--' + boundary + '\r\n' +
                'Content-Disposition: form-data; name="file"; filename="' + cv.Title + '"\r\n' +
                'Content-Type: application/octet-stream\r\n\r\n' +
                cv.VersionData.toString() + '\r\n' +
                '--' + boundary + '--\r\n';

            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint('callout:Google_Drive_Connection/upload/drive/v3/files?uploadType=multipart');
            req.setHeader('Content-Type', 'multipart/form-data; boundary=' + boundary);
            req.setHeader('Authorization', 'Bearer YOUR_ACCESS_TOKEN');
            req.setBodyAsBlob(Blob.valueOf(body));

            try {
                HttpResponse res = http.send(req);
                System.debug('Uploaded: ' + res.getStatus() + ' ' + res.getBody());
            } catch (Exception e) {
                System.debug('Upload error: ' + e.getMessage());
            }
        }
    }
}
*/

/*public static void uploadFile(ContentVersion cv) {
        
        String body = '--foo_bar_baz\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n {\r\n"name": "File from SF"\r\n}\r\n\r\n--foo_bar_baz\r\nContent-Transfer-Encoding: base64\r\nContent-Type: ' + MimeTypeOfContentVersion.mapMimeTypes(cv.FileType) +'\r\n\r\n' + EncodingUtil.base64Encode(cv.VersionData) + '\r\n--foo_bar_baz--';
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:DriveConnect/upload/drive/v3/files?uploadType=multipart');
        request.setHeader('Content-Type', 'multipart/related; boundary=foo_bar_baz');
        request.setHeader('Content-Length', Blob.valueOf(body).size() + '');
        request.setMethod('POST');
        request.setBody(body);
        HttpResponse response = new HttpResponse();
        response = http.send(request);
        system.debug('>>>>response body'+response.getBody());
    }
*/

/*---------------------------------------------------------------------------------------------*/




/*public class contentDocumentLinkController {
    @future(callout=true)
    public static void UploadFileGlobal(Set<Id> contentDocLinkIdSet) {
        List<ContentDocumentLink> contentDocLinkList = [
            SELECT ContentDocumentId, LinkedEntityId 
            FROM ContentDocumentLink 
            WHERE Id IN :contentDocLinkIdSet
        ];

        Set<Id> contentDocumentIdSet = new Set<Id>();
        Map<Id, Id> contentDocToEntityMap = new Map<Id, Id>();
        for (ContentDocumentLink link : contentDocLinkList) {
            contentDocumentIdSet.add(link.ContentDocumentId);
            contentDocToEntityMap.put(link.ContentDocumentId, link.LinkedEntityId);
        }

        List<ContentVersion> contentVersionList = [
            SELECT Id, IsLatest, VersionData, ContentDocumentId, FileExtension 
            FROM ContentVersion 
            WHERE ContentDocumentId IN :contentDocumentIdSet AND IsLatest = true
        ];

        Map<Id, String> recordIdToNameMap = new Map<Id, String>();
        for (Id docId : contentDocToEntityMap.keySet()) {
            Id recordId = contentDocToEntityMap.get(docId);
            SObjectType objType = recordId.getSObjectType();
            String query = 'SELECT Name FROM ' + objType + ' WHERE Id = :recordId LIMIT 1';
            SObject record = Database.query(query);
            recordIdToNameMap.put(recordId, String.valueOf(record.get('Name')));
        }

        try {
            Http http = new Http();
            for (ContentVersion version : contentVersionList) {
                Id recordId = contentDocToEntityMap.get(version.ContentDocumentId);
                String name = recordIdToNameMap.get(recordId);
                String fileName = name + '.' + version.FileExtension;

                String boundary = 'foo_bar_baz';
                String delimiter = '--' + boundary + '\r\n';
                String closeDelimiter = '--' + boundary + '--';

                // Base64 content of the file
                String base64File = EncodingUtil.base64Encode(version.VersionData);

                // JSON metadata
                String metadataJson = '{ "name": "' + fileName + '" }';

                // Construct full multipart body
                String body = '';
                body += delimiter;
                body += 'Content-Type: application/json; charset=UTF-8\r\n\r\n';
                body += metadataJson + '\r\n';
                body += delimiter;
                body += 'Content-Type: application/octet-stream\r\n';
                body += 'Content-Transfer-Encoding: base64\r\n\r\n';
                body += base64File + '\r\n';
                body += closeDelimiter;

                HttpRequest request = new HttpRequest();
                request.setEndpoint('callout:Google_Drive_Connection/upload/drive/v3/files?uploadType=multipart');
                request.setMethod('POST');
                request.setHeader('Content-Type', 'multipart/related; boundary=' + boundary);
                request.setBody(body);

                HttpResponse response = http.send(request);
                System.debug('Upload response: ' + response.getBody());
            }
        } catch (Exception e) {
            System.debug('Upload error: ' + e.getMessage());
        }
    }
}
*/



/*-----------------------------------------------------------------------------Permission --------------------------------------
public class BulkAPIUploader {

    public static void uploadToTargetOrg(String csvData) {
        // Step 1: Create a job
        HttpRequest createReq = new HttpRequest();
        createReq.setEndpoint('callout:TargetOrgBulkAPI/services/data/v60.0/jobs/ingest');
        createReq.setMethod('POST');
        createReq.setHeader('Content-Type', 'application/json');

        Map<String, Object> jobConfig = new Map<String, Object>{
            'object' => 'Account',
            'operation' => 'insert',
            'contentType' => 'CSV',
            'lineEnding' => 'LF'
        };
        createReq.setBody(JSON.serialize(jobConfig));

        Http http = new Http();
        HttpResponse createRes = http.send(createReq);
        System.debug('Job Create Response: ' + createRes.getBody());

        if (createRes.getStatusCode() != 201) {
            System.debug('Failed to create job.');
            return;
        }

        String jobId = (String)((Map<String, Object>)JSON.deserializeUntyped(createRes.getBody())).get('id');

        // Step 2: Upload CSV data
        HttpRequest uploadReq = new HttpRequest();
        uploadReq.setEndpoint('callout:TargetOrgBulkAPI/services/data/v60.0/jobs/ingest/' + jobId + '/batches');
        uploadReq.setMethod('PUT');
        uploadReq.setHeader('Content-Type', 'text/csv');
        uploadReq.setBody(csvData);

        HttpResponse uploadRes = http.send(uploadReq);
        System.debug('Upload Response: ' + uploadRes.getBody());

        // Step 3: Close job
        HttpRequest closeReq = new HttpRequest();
        closeReq.setEndpoint('callout:TargetOrgBulkAPI/services/data/v60.0/jobs/ingest/' + jobId);
        closeReq.setMethod('PATCH');
        closeReq.setHeader('Content-Type', 'application/json');
        closeReq.setBody('{"state":"UploadComplete"}');

        HttpResponse closeRes = http.send(closeReq);
        System.debug('Close Job Response: ' + closeRes.getBody());

        // Optional: Check status
        HttpRequest statusReq = new HttpRequest();
        statusReq.setEndpoint('callout:TargetOrgBulkAPI/services/data/v60.0/jobs/ingest/' + jobId);
        statusReq.setMethod('GET');

        HttpResponse statusRes = http.send(statusReq);
        System.debug('Job Status: ' + statusRes.getBody());
    }
}
*/


/*public class AccountTransferService {
    public static void transferAccountWithRelated(String accountId) {
        // Step 1: Query records from Source Org
        Account acc = [
            SELECT Id, Name, Phone
            FROM Account
            WHERE Id = :accountId
            LIMIT 1
        ];

        List<Contact> contacts = [
            SELECT FirstName, LastName, Email
            FROM Contact
            WHERE AccountId = :acc.Id
        ];

        List<Opportunity> opps = [
            SELECT Name, StageName, CloseDate, Amount
            FROM Opportunity
            WHERE AccountId = :acc.Id
        ];

        // Step 2: Build JSON for Composite Tree
        Map<String, Object> payload = new Map<String, Object>();
        List<Object> records = new List<Object>();

        // Account
        Map<String, Object> accMap = new Map<String, Object>();
        accMap.put("attributes", new Map<String, String>{
            "type" => "Account",
            "referenceId" => "refAccount"
        });
        accMap.put("Name", acc.Name);
        accMap.put("Phone", acc.Phone);
        records.add(accMap);

        // Contacts
        for (Contact c : contacts) {
            Map<String, Object> conMap = new Map<String, Object>();
            conMap.put("attributes", new Map<String, String>{
                "type" => "Contact",
                "referenceId" => 'refContact_' + c.LastName
            });
            conMap.put("FirstName", c.FirstName);
            conMap.put("LastName", c.LastName);
            conMap.put("Email", c.Email);
            conMap.put("AccountId", "@refAccount"); // Reference to Account
            records.add(conMap);
        }

        // Opportunities
        for (Opportunity o : opps) {
            Map<String, Object> oppMap = new Map<String, Object>();
            oppMap.put("attributes", new Map<String, String>{
                "type" => "Opportunity",
                "referenceId" => 'refOpp_' + o.Name
            });
            oppMap.put("Name", o.Name);
            oppMap.put("StageName", o.StageName);
            oppMap.put("CloseDate", o.CloseDate.format());
            oppMap.put("Amount", o.Amount);
            oppMap.put("AccountId", "@refAccount"); // Reference to Account
            records.add(oppMap);
        }

        payload.put("records", records);

        // Step 3: Call Composite Tree API using Named Credential
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:TargetOrgNamedCred/services/data/v60.0/composite/tree/Account');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(payload));

        Http http = new Http();
        HttpResponse res = http.send(req);

        System.debug('Response: ' + res.getBody());
    }
}
Account acc = [
    SELECT Id, Name, Phone,
        (SELECT Id, FirstName, LastName, Email FROM Contacts),
        (SELECT Id, Name, StageName, CloseDate, Amount FROM Opportunities)
    FROM Account
    WHERE Id = :accountId
    LIMIT 1
];

*/

/*public class MultiAccountTransferService {
    public static void transferAccounts(List<Id> accountIds) {
        List<Account> accounts = [
            SELECT Id, Name, Phone,
                (SELECT Id, FirstName, LastName, Email FROM Contacts),
                (SELECT Id, Name, StageName, CloseDate, Amount FROM Opportunities)
            FROM Account
            WHERE Id IN :accountIds
        ];

        Map<String, Object> payload = new Map<String, Object>();
        List<Object> records = new List<Object>();
        Integer index = 1;

        for (Account acc : accounts) {
            String accRef = 'refAcc_' + index;

            // Account record
            Map<String, Object> accMap = new Map<String, Object>{
                'attributes' => new Map<String, String>{
                    'type' => 'Account',
                    'referenceId' => accRef
                },
                'Name' => acc.Name,
                'Phone' => acc.Phone
            };
            records.add(accMap);

            // Contacts
            for (Contact c : acc.Contacts) {
                records.add(new Map<String, Object>{
                    'attributes' => new Map<String, String>{
                        'type' => 'Contact',
                        'referenceId' => 'refCon_' + c.LastName + index
                    },
                    'FirstName' => c.FirstName,
                    'LastName' => c.LastName,
                    'Email' => c.Email,
                    'AccountId' => '@' + accRef
                });
            }

            // Opportunities
            for (Opportunity o : acc.Opportunities) {
                records.add(new Map<String, Object>{
                    'attributes' => new Map<String, String>{
                        'type' => 'Opportunity',
                        'referenceId' => 'refOpp_' + o.Name + index
                    },
                    'Name' => o.Name,
                    'StageName' => o.StageName,
                    'CloseDate' => o.CloseDate.format(),
                    'Amount' => o.Amount,
                    'AccountId' => '@' + accRef
                });
            }

            index++;
        }

        payload.put('records', records);

        // Call Composite Tree API via Named Credential
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:TargetOrgNamedCred/services/data/v60.0/composite/tree/Account');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(payload));

        Http http = new Http();
        HttpResponse res = http.send(req);
        System.debug('Response: ' + res.getBody());
    }
}
*/


/*public class AccountDataMigrator {
    public static void transferDataToTargetOrg(List<Id> accountIds) {
        // Step 1: Query accounts with related contacts and opportunities
        List<Account> accounts = [
            SELECT Name, Phone,
                (SELECT FirstName, LastName, Email FROM Contacts),
                (SELECT Name, StageName, CloseDate FROM Opportunities)
            FROM Account
            WHERE Id IN :accountIds
        ];

        // Step 2: Build composite request
        List<Map<String, Object>> compositeReq = new List<Map<String, Object>>();
        Integer counter = 1;

        for (Account acc : accounts) {
            String refAcc = 'refAcc' + counter;

            // Add Account insert request
            compositeReq.add(new Map<String, Object>{
                'method' => 'POST',
                'url' => '/services/data/v60.0/sobjects/Account',
                'referenceId' => refAcc,
                'body' => new Map<String, Object>{
                    'Name' => acc.Name,
                    'Phone' => acc.Phone
                }
            });

            // Add Contact inserts
            for (Contact con : acc.Contacts) {
                compositeReq.add(new Map<String, Object>{
                    'method' => 'POST',
                    'url' => '/services/data/v60.0/sobjects/Contact',
                    'referenceId' => 'refCon' + counter,
                    'body' => new Map<String, Object>{
                        'FirstName' => con.FirstName,
                        'LastName' => con.LastName,
                        'Email' => con.Email,
                        'AccountId' => '@' + refAcc
                    }
                });
            }

            // Add Opportunity inserts
            for (Opportunity opp : acc.Opportunities) {
                compositeReq.add(new Map<String, Object>{
                    'method' => 'POST',
                    'url' => '/services/data/v60.0/sobjects/Opportunity',
                    'referenceId' => 'refOpp' + counter,
                    'body' => new Map<String, Object>{
                        'Name' => opp.Name,
                        'StageName' => opp.StageName,
                        'CloseDate' => String.valueOf(opp.CloseDate),
                        'AccountId' => '@' + refAcc
                    }
                });
            }

            counter++;
        }

        // Step 3: Final JSON payload
        Map<String, Object> payload = new Map<String, Object>{
            'allOrNone' => true,
            'compositeRequest' => compositeReq
        };

        // Step 4: Prepare HTTP request
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:TargetOrg/services/data/v60.0/composite');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(payload));

        // Step 5: Send request
        Http http = new Http();
        HttpResponse res;
        try {
            res = http.send(req);
            System.debug('Status: ' + res.getStatus());
            System.debug('Response: ' + res.getBody());
        } catch (Exception e) {
            System.debug('Error sending composite request: ' + e.getMessage());
        }
    }
}
*/


//-----------------------------------------------------------------------------------------------------//
/*<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Salesforce Web-to-Lead Form</title>
  <meta http-equiv="Content-type" content="text/html; charset=UTF-8">
  <style>
    body {
      font-family: Arial, sans-serif;
      background-color: #f4f6f9;
      display: flex;
      justify-content: center;
      align-items: center;
      height: 100vh;
      margin: 0;
    }

    form {
      background: #fff;
      padding: 30px 40px;
      border-radius: 10px;
      box-shadow: 0 4px 8px rgba(0,0,0,0.1);
      max-width: 400px;
      width: 100%;
    }

    form label {
      display: block;
      margin-bottom: 6px;
      font-weight: bold;
    }

    form input[type="text"] {
      width: 100%;
      padding: 10px;
      margin-bottom: 20px;
      border: 1px solid #ccc;
      border-radius: 5px;
      box-sizing: border-box;
    }

    form input[type="submit"] {
      width: 100%;
      background-color: #0070d2;
      color: white;
      padding: 12px;
      border: none;
      border-radius: 5px;
      font-size: 16px;
      cursor: pointer;
    }

    form input[type="submit"]:hover {
      background-color: #005bb5;
    }
  </style>

  <script>
    function validateForm(event) {
      const requiredFields = ['first_name', 'last_name', 'email', 'company', 'city', 'state'];

      for (let i = 0; i < requiredFields.length; i++) {
        const field = document.getElementById(requiredFields[i]);
        if (!field.value.trim()) {
          alert("Please fill all the fields.");
          field.focus();
          event.preventDefault();
          return false;
        }
      }

      return true;
    }
  </script>
</head>
<body>

  <form onsubmit="return validateForm(event)" 
        action="https://webto.salesforce.com/servlet/servlet.WebToLead?encoding=UTF-8&orgId=00DQy00000Lbldb" 
        method="POST">
    
    <!-- Salesforce required hidden fields -->
    <input type="hidden" name="oid" value="00DQy00000Lbldb">
    <input type="hidden" name="retURL" value="https://show2-dev-ed.develop.lightning.force.com/lightning/o/Lead/pipelineInspection?filterName=00BQy00000bBMj3MAG">

    <!-- Lead Fields -->
    <label for="first_name">First Name</label>
    <input id="first_name" maxlength="40" name="first_name" type="text" />

    <label for="last_name">Last Name</label>
    <input id="last_name" maxlength="80" name="last_name" type="text" />

    <label for="email">Email</label>
    <input id="email" maxlength="80" name="email" type="text" />

    <label for="company">Company</label>
    <input id="company" maxlength="40" name="company" type="text" />

    <label for="city">City</label>
    <input id="city" maxlength="40" name="city" type="text" />

    <label for="state">State/Province</label>
    <input id="state" maxlength="20" name="state" type="text" />

    <input type="submit" value="Submit Lead">
  </form>

</body>
</html>
*/

//=======================================================================================================================
//red alert email 
/*<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Salesforce Web-to-Lead Form</title>
  <meta http-equiv="Content-type" content="text/html; charset=UTF-8">
  <style>
    body {
      font-family: Arial, sans-serif;
      background-color: #f4f6f9;
      display: flex;
      justify-content: center;
      align-items: center;
      height: 100vh;
      margin: 0;
    }

    form {
      background: #fff;
      padding: 30px 40px;
      border-radius: 10px;
      box-shadow: 0 4px 8px rgba(0,0,0,0.1);
      max-width: 400px;
      width: 100%;
    }

    form label {
      display: block;
      margin-bottom: 6px;
      font-weight: bold;
    }

    form input[type="text"] {
      width: 100%;
      padding: 10px;
      margin-bottom: 20px;
      border: 1px solid #ccc;
      border-radius: 5px;
      box-sizing: border-box;
      transition: border-color 0.3s;
    }

    form input[type="text"].error {
      border: 2px solid red;
    }

    form input[type="submit"] {
      width: 100%;
      background-color: #0070d2;
      color: white;
      padding: 12px;
      border: none;
      border-radius: 5px;
      font-size: 16px;
      cursor: pointer;
    }

    form input[type="submit"]:hover {
      background-color: #005bb5;
    }
  </style>

  <script>
    function validateForm(event) {
      const requiredFields = ['first_name', 'last_name', 'email', 'company', 'city', 'state'];
      let isValid = true;

      requiredFields.forEach(function(id) {
        const field = document.getElementById(id);
        if (!field.value.trim()) {
          field.classList.add("error");
          isValid = false;
        } else {
          field.classList.remove("error");
        }
      });

      if (!isValid) {
        event.preventDefault();
      }

      return isValid;
    }
  </script>
</head>
<body>

  <form onsubmit="return validateForm(event)" 
        action="https://webto.salesforce.com/servlet/servlet.WebToLead?encoding=UTF-8&orgId=00DQy00000Lbldb" 
        method="POST">
    
    <!-- Salesforce required hidden fields -->
    <input type="hidden" name="oid" value="00DQy00000Lbldb">
    <input type="hidden" name="retURL" value="https://show2-dev-ed.develop.lightning.force.com/lightning/o/Lead/pipelineInspection?filterName=00BQy00000bBMj3MAG">

    <!-- Lead Fields -->
    <label for="first_name">First Name</label>
    <input id="first_name" maxlength="40" name="first_name" type="text" />

    <label for="last_name">Last Name</label>
    <input id="last_name" maxlength="80" name="last_name" type="text" />

    <label for="email">Email</label>
    <input id="email" maxlength="80" name="email" type="text" />

    <label for="company">Company</label>
    <input id="company" maxlength="40" name="company" type="text" />

    <label for="city">City</label>
    <input id="city" maxlength="40" name="city" type="text" />

    <label for="state">State/Province</label>
    <input id="state" maxlength="20" name="state" type="text" />

    <input type="submit" value="Submit Lead">
  </form>

</body>
</html>

*/

//============================================Email to lead ============================================================//
//global class ConvertEmailToLead implements Messaging.InboundEmailHandler {
    
    /*global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        List<String> recordList = new List<String>();
        List<String> addressList = new List<String>();
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        List<RecordType> recordTypeList = [select Id,Name from RecordType where sObjectType='Lead'];
        Lead newLead = new Lead();
        newLead.FirstName = email?.fromName?.substringBefore(' ');
        newLead.LastName = email?.fromName?.substringAfter(' ');
        newLead.Company = email?.subject;
        List<String> emailVar = email?.ToAddresses;
        Map<String,String> recordTypeWithEmailMap = new Map<String,String>(); 
        system.debug(newLead);
        
        try {
            insert newLead;            
            List<Attachment> leadAttachments = new List<Attachment>();            
            for (Messaging.InboundEmail.BinaryAttachment attachment : email.binaryAttachments) {
                Attachment leadAttachment = new Attachment();
                leadAttachment.ParentId = newLead.Id;
                leadAttachment.Name = attachment.fileName;
                leadAttachment.Body = attachment.body;                
                leadAttachments.add(leadAttachment);
            }
            system.debug(leadAttachments);
            if (!leadAttachments.isEmpty()) {
                insert leadAttachments;
            }
            
            result.success = true;
        } catch (Exception ex) {
            result.message = 'Error creating lead: ' + ex.getMessage();
            
        }
        
        return result;
    }
    
}
*/

//===================================================================== html css code =========================================//
/*<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Google Form Styled Salesforce Web-To-Lead</title>
  <style>
   body {
  font-family: 'Google Sans', Roboto, Arial, sans-serif;
  background: url('https://www.researchgate.net/publication/353354461/figure/fig1/AS:1047848296660993@1626837910959/One-of-the-widely-used-proctoring-system-ProctorU-where-Proctors-are-monitoring-online.jpg') no-repeat center center;
  background-size: cover;
  padding: 40px;
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 100vh;
  line-height: 1.2;
}

  form {
  background-color: white;
  padding: 15px 20px; 
  border-radius: 8px;
  box-shadow: 0 4px 12px rgba(0,0,0,0.1);
  width: 100%;
  max-width: 500px; 
}
   label {
  font-weight: 500;
  margin-bottom: 3px;
  display: block;
  margin-top: 8px; 
  font-size: 14px;
}
  input[type="text"],
select {
  width: 100%;
  padding: 5px 8px; 
  border-radius: 3px;
  border: 1px solid #ccc;
  font-size: 13px;
  line-height: 1.2; 
}

   input[type="submit"] {
  margin-top: 15px;
  background-color: #1a73e8;
  color: white;
  padding: 8px 16px; 
  font-size: 14px;
  border: none;
  border-radius: 4px;
  cursor: pointer;
}

    input[type="submit"]:hover {
      background-color: #155ab6;
    }

    br {
      display: none;
    }
  </style>
</head>
<body>

<form action="https://webto.salesforce.com/servlet/servlet.WebToLead?encoding=UTF-8&orgId=00DgL000005eAYr" method="POST">

  <input type="hidden" name="oid" value="00DgL000005eAYr">
  <input type="hidden" name="retURL" value="http://www.google.com">

  <label for="salutation">Salutation</label>
  <select id="salutation" name="salutation" required>
    <option value="">--None--</option>
    <option value="Mr.">Mr.</option>
    <option value="Ms.">Ms.</option>
    <option value="Mrs.">Mrs.</option>
    <option value="Dr.">Dr.</option>
    <option value="Prof.">Prof.</option>
    <option value="Mx.">Mx.</option>
  </select>

  <label for="first_name">First Name</label>
  <input id="first_name" name="first_name" type="text" maxlength="40" required>

  <label for="last_name">Last Name</label>
  <input id="last_name" name="last_name" type="text" maxlength="80" required>

  <label for="email">Email</label>
  <input id="email" name="email" type="text" maxlength="80" required>

  <label for="phone">Phone</label>
  <input id="phone" name="phone" type="text" maxlength="40" required>

  <label for="title">Title</label>
  <input id="title" name="title" type="text" maxlength="40" required>

  <label for="00NgL0000120wC1">Institution Type</label>
  <select id="00NgL0000120wC1" name="00NgL0000120wC1" required>
    <option value="">--None--</option>
    <option value="School">School</option>
    <option value="College / University">College / University</option>
    <option value="Coaching Institute">Coaching Institute</option>
    <option value="Government Exam Body">Government Exam Body</option>
    <option value="Corporate / Training Org">Corporate / Training Org</option>
    <option value="EdTech Platform">EdTech Platform</option>
  </select>

  <label for="company">Company</label>
  <input id="company" name="company" type="text" maxlength="40" required>

  <label for="00NgL000011tBbF">Region</label>
  <select id="00NgL000011tBbF" name="00NgL000011tBbF" required>
    <option value="">--None--</option>
    <option value="East">East</option>
    <option value="West">West</option>
    <option value="North">North</option>
    <option value="South">South</option>
  </select>

  <label for="revenue">Annual Revenue</label>
  <input id="revenue" name="revenue" type="text" required>

  <label for="00NgL0000116u3V">Proctoring Interest</label>
  <select id="00NgL0000116u3V" name="00NgL0000116u3V" required>
    <option value="">--None--</option>
    <option value="In-Person">In-Person</option>
    <option value="Virtual">Virtual</option>
    <option value="Hybrid">Hybrid</option>
  </select>

  <label for="00NgL000011tAti">Estimated Budget</label>
  <select id="00NgL000011tAti" name="00NgL000011tAti" required>
    <option value="">--None--</option>
    <option value="&lt; ₹50K">&lt; ₹50K</option>
    <option value="₹50K – ₹1L">₹50K – ₹1L</option>
    <option value="₹1L – ₹2L">₹1L – ₹2L</option>
    <option value="₹2L – ₹5L">₹2L – ₹5L</option>
    <option value="₹5L+">₹5L+</option>
  </select>

  <label for="00NgL0000120bSY">Student Range</label>
  <select id="00NgL0000120bSY" name="00NgL0000120bSY" required>
    <option value="">--None--</option>
    <option value="&lt; 500">&lt; 500</option>
    <option value="500 – 1,000">500 – 1,000</option>
    <option value="1,001 – 2,000">1,001 – 2,000</option>
    <option value="2,001 – 5,000">2,001 – 5,000</option>
    <option value="5,001+">5,001+</option>
  </select>

  <label for="00NgL000011tZ7i">Exam Timeline</label>
  <input id="00NgL000011tZ7i" name="00NgL000011tZ7i" type="text" required>

  <label for="00NgL000011t0xb">LMS Used</label>
  <input id="00NgL000011t0xb" name="00NgL000011t0xb" type="text" maxlength="63" required>

  <label for="city">City</label>
  <input id="city" name="city" type="text" maxlength="40" required>

  <label for="country_code">Country</label>
  <select id="country_code" name="country_code" required>
<option value="AL">India</option>
<option value="DZ">Algeria</option>
<option value="AD">Andorra</option>
<option value="AO">Angola</option>
<option value="AI">Anguilla</option>
<option value="AQ">Antarctica</option>
<option value="AG">Antigua and Barbuda</option>
<option value="AR">Argentina</option>
<option value="AM">Armenia</option>
<option value="AW">Aruba</option>
<option value="AU">Australia</option>
<option value="AT">Austria</option>
<option value="AZ">Azerbaijan</option>
<option value="BS">Bahamas</option>
<option value="BH">Bahrain</option>
<option value="BD">Bangladesh</option>
<option value="BB">Barbados</option>
<option value="BY">Belarus</option>
<option value="BE">Belgium</option>
<option value="BZ">Belize</option>
<option value="BJ">Benin</option>
<option value="BM">Bermuda</option>
<option value="BT">Bhutan</option>
<option value="BO">Bolivia, Plurinational State of</option>
<option value="BQ">Bonaire, Sint Eustatius and Saba</option>
<option value="BA">Bosnia and Herzegovina</option>
<option value="BW">Botswana</option>
<option value="BV">Bouvet Island</option>
<option value="BR">Brazil</option>
<option value="IO">British Indian Ocean Territory</option>
<option value="BN">Brunei Darussalam</option>
<option value="BG">Bulgaria</option>
<option value="BF">Burkina Faso</option>
<option value="BI">Burundi</option>
<option value="KH">Cambodia</option>
<option value="CM">Cameroon</option>
<option value="CA">Canada</option>
<option value="CV">Cape Verde</option>
<option value="KY">Cayman Islands</option>
<option value="CF">Central African Republic</option>
<option value="TD">Chad</option>
<option value="CL">Chile</option>
<option value="CN">China</option>
<option value="CX">Christmas Island</option>
<option value="CC">Cocos (Keeling) Islands</option>
<option value="CO">Colombia</option>
<option value="KM">Comoros</option>
<option value="CG">Congo</option>
<option value="CD">Congo, the Democratic Republic of the</option>
<option value="CK">Cook Islands</option>
<option value="CR">Costa Rica</option>
<option value="CI">Cote d&#39;Ivoire</option>
<option value="HR">Croatia</option>
<option value="CW">Curaçao</option>
<option value="CY">Cyprus</option>
<option value="CZ">Czechia</option>
<option value="DK">Denmark</option>
<option value="DJ">Djibouti</option>
<option value="DM">Dominica</option>
<option value="DO">Dominican Republic</option>
<option value="EC">Ecuador</option>
<option value="EG">Egypt</option>
<option value="SV">El Salvador</option>
<option value="GQ">Equatorial Guinea</option>
<option value="ER">Eritrea</option>
<option value="EE">Estonia</option>
<option value="SZ">Eswatini</option>
<option value="ET">Ethiopia</option>
<option value="FK">Falkland Islands (Malvinas)</option>
<option value="FO">Faroe Islands</option>
<option value="FJ">Fiji</option>
<option value="FI">Finland</option>
<option value="FR">France</option>
<option value="GF">French Guiana</option>
<option value="PF">French Polynesia</option>
<option value="TF">French Southern Territories</option>
<option value="GA">Gabon</option>
<option value="GM">Gambia</option>
<option value="GE">Georgia</option>
<option value="DE">Germany</option>
<option value="GH">Ghana</option>
<option value="GI">Gibraltar</option>
<option value="GR">Greece</option>
<option value="GL">Greenland</option>
<option value="GD">Grenada</option>
<option value="GP">Guadeloupe</option>
<option value="GT">Guatemala</option>
<option value="GG">Guernsey</option>
<option value="GN">Guinea</option>
<option value="GW">Guinea-Bissau</option>
<option value="GY">Guyana</option>
<option value="HT">Haiti</option>
<option value="HM">Heard Island and McDonald Islands</option>
<option value="VA">Holy See (Vatican City State)</option>
<option value="HN">Honduras</option>
<option value="HU">Hungary</option>
<option value="IS">Iceland</option>
<option value="IN">India</option>
<option value="ID">Indonesia</option>
<option value="IQ">Iraq</option>
<option value="IE">Ireland</option>
<option value="IM">Isle of Man</option>
<option value="IL">Israel</option>
<option value="IT">Italy</option>
<option value="JM">Jamaica</option>
<option value="JP">Japan</option>
<option value="JE">Jersey</option>
<option value="JO">Jordan</option>
<option value="KZ">Kazakhstan</option>
<option value="KE">Kenya</option>
<option value="KI">Kiribati</option>
<option value="KR">Korea, Republic of</option>
<option value="XK">Kosovo</option>
<option value="KW">Kuwait</option>
<option value="KG">Kyrgyzstan</option>
<option value="LA">Lao People&#39;s Democratic Republic</option>
<option value="LV">Latvia</option>
<option value="LB">Lebanon</option>
<option value="LS">Lesotho</option>
<option value="LR">Liberia</option>
<option value="LY">Libya</option>
<option value="LI">Liechtenstein</option>
<option value="LT">Lithuania</option>
<option value="LU">Luxembourg</option>
<option value="MO">Macao</option>
<option value="MG">Madagascar</option>
<option value="MW">Malawi</option>
<option value="MY">Malaysia</option>
<option value="MV">Maldives</option>
<option value="ML">Mali</option>
<option value="MT">Malta</option>
<option value="MQ">Martinique</option>
<option value="MR">Mauritania</option>
<option value="MU">Mauritius</option>
<option value="YT">Mayotte</option>
<option value="MX">Mexico</option>
<option value="MD">Moldova, Republic of</option>
<option value="MC">Monaco</option>
<option value="MN">Mongolia</option>
<option value="ME">Montenegro</option>
<option value="MS">Montserrat</option>
<option value="MA">Morocco</option>
<option value="MZ">Mozambique</option>
<option value="MM">Myanmar</option>
<option value="NA">Namibia</option>
<option value="NR">Nauru</option>
<option value="NP">Nepal</option>
<option value="NL">Netherlands</option>
<option value="NC">New Caledonia</option>
<option value="NZ">New Zealand</option>
<option value="NI">Nicaragua</option>
<option value="NE">Niger</option>
<option value="NG">Nigeria</option>
<option value="NU">Niue</option>
<option value="NF">Norfolk Island</option>
<option value="MK">North Macedonia</option>
<option value="NO">Norway</option>
<option value="OM">Oman</option>
<option value="PK">Pakistan</option>
<option value="PS">Palestine</option>
<option value="PA">Panama</option>
<option value="PG">Papua New Guinea</option>
<option value="PY">Paraguay</option>
<option value="PE">Peru</option>
<option value="PH">Philippines</option>
<option value="PN">Pitcairn</option>
<option value="PL">Poland</option>
<option value="PT">Portugal</option>
<option value="QA">Qatar</option>
<option value="RE">Reunion</option>
<option value="RO">Romania</option>
<option value="RU">Russian Federation</option>
<option value="RW">Rwanda</option>
<option value="BL">Saint Barthélemy</option>
<option value="SH">Saint Helena, Ascension and Tristan da Cunha</option>
<option value="KN">Saint Kitts and Nevis</option>
<option value="LC">Saint Lucia</option>
<option value="MF">Saint Martin (French part)</option>
<option value="PM">Saint Pierre and Miquelon</option>
<option value="VC">Saint Vincent and the Grenadines</option>
<option value="WS">Samoa</option>
<option value="SM">San Marino</option>
<option value="ST">Sao Tome and Principe</option>
<option value="SA">Saudi Arabia</option>
<option value="SN">Senegal</option>
<option value="RS">Serbia</option>
<option value="SC">Seychelles</option>
<option value="SL">Sierra Leone</option>
<option value="SG">Singapore</option>
<option value="SX">Sint Maarten (Dutch part)</option>
<option value="SK">Slovakia</option>
<option value="SI">Slovenia</option>
<option value="SB">Solomon Islands</option>
<option value="SO">Somalia</option>
<option value="ZA">South Africa</option>
<option value="GS">South Georgia and the South Sandwich Islands</option>
<option value="SS">South Sudan</option>
<option value="ES">Spain</option>
<option value="LK">Sri Lanka</option>
<option value="SR">Suriname</option>
<option value="SJ">Svalbard and Jan Mayen</option>
<option value="SE">Sweden</option>
<option value="CH">Switzerland</option>
<option value="TW">Taiwan</option>
<option value="TJ">Tajikistan</option>
<option value="TZ">Tanzania, United Republic of</option>
<option value="TH">Thailand</option>
<option value="TL">Timor-Leste</option>
<option value="TG">Togo</option>
<option value="TK">Tokelau</option>
<option value="TO">Tonga</option>
<option value="TT">Trinidad and Tobago</option>
<option value="TN">Tunisia</option>
<option value="TR">Türkiye</option>
<option value="TM">Turkmenistan</option>
<option value="TC">Turks and Caicos Islands</option>
<option value="TV">Tuvalu</option>
<option value="UG">Uganda</option>
<option value="UA">Ukraine</option>
<option value="AE">United Arab Emirates</option>
<option value="GB">United Kingdom</option>
<option value="US">United States</option>
<option value="UY">Uruguay</option>
<option value="UZ">Uzbekistan</option>
<option value="VU">Vanuatu</option>
<option value="VE">Venezuela, Bolivarian Republic of</option>
<option value="VN">Vietnam</option>
<option value="VG">Virgin Islands, British</option>
<option value="WF">Wallis and Futuna</option>
<option value="EH">Western Sahara</option>
<option value="YE">Yemen</option>
<option value="ZM">Zambia</option>
<option value="ZW">Zimbabwe</option>
  </select>

  <label for="state_code">State/Province</label>
  <select id="state_code" name="state_code" required>
   <option value="AP">Andhra Pradesh</option>
<option value="AR">Arunachal Pradesh</option>
<option value="AS">Assam</option>
<option value="BR">Bihar</option>
<option value="CH">Chandigarh</option>
<option value="CT">Chhattisgarh</option>
<option value="DN">Dadra and Nagar Haveli</option>
<option value="DD">Daman and Diu</option>
<option value="DL">Delhi</option>
<option value="GA">Goa</option>
<option value="GJ">Gujarat</option>
<option value="HR">Haryana</option>
<option value="HP">Himachal Pradesh</option>
<option value="JK">Jammu and Kashmir</option>
<option value="JH">Jharkhand</option>
<option value="KA">Karnataka</option>
<option value="KL">Kerala</option>
<option value="LD">Lakshadweep</option>
<option value="MP">Madhya Pradesh</option>
<option value="MH">Maharashtra</option>
<option value="MN">Manipur</option>
<option value="ML">Meghalaya</option>
<option value="MZ">Mizoram</option>
<option value="NL">Nagaland</option>
<option value="OR">Odisha</option>
<option value="PY">Puducherry</option>
<option value="PB">Punjab</option>
<option value="RJ">Rajasthan</option>
<option value="SK">Sikkim</option>
<option value="TN">Tamil Nadu</option>
<option value="TG">Telangana</option>
<option value="TR">Tripura</option>
<option value="UT">Uttarakhand</option>
<option value="UP">Uttar Pradesh</option>
<option value="WB">West Bengal</option>
</select><br>

    <!-- ... other Indian states ... -->
  </select>

  <input type="submit" name="submit" value="Submit">
</form>

</body>
</html>
*/
 // mukul1234& , mukul.gahlot@algocirrus.com