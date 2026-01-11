public class Skipmissingrelatedrecord  {
    // Static method to process the JSON string
    public static void processString() {
        String jsonString = '{"Account": {"Name" : "Mukulsalesforce", "Website": "mukulwww.com", "Contacts": ['
            + '{"FirstName": "John", "LastName": "Sena"},'
            + '{"FirstName": "Steve"},'  // ❌ Missing LastName (will be skipped)
            + '{"FirstName": "Emma", "LastName": "Johnson"},'
            + '{"FirstName": "Mike", "LastName": "Tyson"}'
            + ']}}';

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
                System.debug('Processing Object: ' + objectName);

                Object objData = jsonData.get(objectName);
                if (objData instanceof Map<String, Object>) {
                    Map<String, Object> fieldData = (Map<String, Object>) objData;
                    SObject record = sObjectType.newSObject();
                    Map<String, Schema.SObjectField> fieldMap = sObjectType.getDescribe().fields.getMap();

                    // Populate fields
                    for (String fieldName : fieldData.keySet()) {
                        if (fieldMap.containsKey(fieldName)) {
                            record.put(fieldName, fieldData.get(fieldName));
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

    // Method to process child records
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

            List<SObject> childSObjects = new List<SObject>();
            Map<String, Schema.SObjectField> childFieldMap = childType.getDescribe().fields.getMap();

            for (Object childData : childRecords) {
                if (childData instanceof Map<String, Object>) {
                    Map<String, Object> childFieldData = (Map<String, Object>) childData;
                    SObject childRecord = childType.newSObject();
                    childRecord.put(parentFieldName, parentId);

                    Boolean hasAllRequiredFields = true;

                    // ✅ Check for mandatory fields
                    for (String field : childFieldMap.keySet()) {
                        if (!childFieldMap.get(field).getDescribe().isNillable() && !childFieldData.containsKey(field)) {
                            System.debug('Skipping child record creation. Missing required field: ' + field);
                            hasAllRequiredFields = false;
                            break; // Skip this record
                        }
                    }

                    if (!hasAllRequiredFields) {
                        continue; // Move to the next record
                    }

                    // ✅ Populate valid fields
                    for (String field : childFieldData.keySet()) {
                        if (childFieldMap.containsKey(field)) {
                            childRecord.put(field, childFieldData.get(field));
                        }
                    }

                    childSObjects.add(childRecord);
                }
            }

            // ✅ Insert only valid child records
            if (!childSObjects.isEmpty()) {
                insert childSObjects;
                System.debug('Inserted Child Records: ' + childSObjects);
            }
        } catch (Exception e) {
            System.debug('Error in processing child records: ' + e.getMessage());
        }
    }
}