@RestResource(urlMapping='/account/*')
global class DocumentUploadService {
    @HttpPost
    global static void uploadFiles() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        try {
            String body = req.requestBody.toString();
            List<Object> records = (List<Object>) JSON.deserializeUntyped(body);

            // Collect unique account names
            Set<String> accountNames = new Set<String>();
            for (Object obj : records) {
                Map<String, Object> record = (Map<String, Object>) obj;
                accountNames.add((String) record.get('accountName'));
            }

            //  Query existing accounts
            Map<String, Id> accountNameToIdMap = new Map<String, Id>();
           
            
            List<Account> accountRecordList = [select id , Name from account where Name IN :accountNames];
            for(account accRecord :accountRecordList){
                accountNameToIdMap.put(accRecord.Name, accRecord.Id);
            }

            //  Ensure all accounts exist
            for (String accName : accountNames) {
                if (!accountNameToIdMap.containsKey(accName)) { 
                    Account acc = new Account(Name = accName);
                    insert acc;
                    accountNameToIdMap.put(accName, acc.Id);
                }
            }

            //  Get all Linked ContentDocuments for the accounts
            Set<Id> accountIds = new Set<Id>(accountNameToIdMap.values());

            Map<Id, Map<String, Id>> accountToTitleToDocIdMap = new Map<Id, Map<String, Id>>();
            List<ContentDocumentLink> documentList =[SELECT ContentDocumentId, LinkedEntityId,ContentDocument.LatestPublishedVersion.Title
                                            FROM ContentDocumentLink WHERE LinkedEntityId IN :accountIds];
           
                for(ContentDocumentLink link:documentList){
                      Id accId = link.LinkedEntityId;
                      String title = link.ContentDocument.LatestPublishedVersion.Title;
                      if (!accountToTitleToDocIdMap.containsKey(accId)) {
                      accountToTitleToDocIdMap.put(accId, new Map<String, Id>());
                      }
                accountToTitleToDocIdMap.get(accId).put(title, link.ContentDocumentId);
             }

            //  Process incoming files
            for (Object obj : records) {
                Map<String, Object> record = (Map<String, Object>) obj;
                String base64Data = (String) record.get('base64Data');
                String fileName = (String) record.get('fileName');
                String accountName = (String) record.get('accountName');

                Id accountId = accountNameToIdMap.get(accountName);

                // Check if document already exists
                Id existingDocId = null;
                if (accountToTitleToDocIdMap.containsKey(accountId)) {
                    Map<String, Id> titleMap = accountToTitleToDocIdMap.get(accountId);
                    if (titleMap.containsKey(fileName)) {
                        existingDocId = titleMap.get(fileName);
                    }
                }

                // Prepare new version or new doc
                ContentVersion newVersion = new ContentVersion();
                newVersion.Title = fileName;
                newVersion.PathOnClient = 'Contacts.csv';
                newVersion.VersionData = EncodingUtil.base64Decode(base64Data);

                if (existingDocId != null) {
                    newVersion.ContentDocumentId = existingDocId;
                } else {
                    newVersion.FirstPublishLocationId = accountId;
                }

                insert newVersion;
            }

            res.statusCode = 200;
            res.responseBody = Blob.valueOf('Documents uploaded or updated successfully.');
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('Error: ' + e.getMessage());
            System.debug('Upload Error: ' + e.getMessage());
        }
    }
}