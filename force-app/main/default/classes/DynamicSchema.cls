public class DynamicSchema {

    public static void createRecordsNew() {
        // Sample JSON string containing parent object (Account) and child list (Contact1)
        String jsonString = '{"Account": {"Name": "Secure Account501", "Website": "example.com", "Contact": [ {"FirstName": "John", "LastName": "Doe"}, {"FirstName": "Jane"}]}}';

        // Deserialize JSON into untyped Map
        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(jsonString);

        // Get all object types available in the org
        Map<String, Schema.SObjectType> globalDescribe = Schema.getGlobalDescribe();

        // Store inserted parent record Ids (key = object name, value = record Id)
        Map<String, Id> parentIds = new Map<String, Id>();

        // Iterate through each top-level object in the JSON (e.g., Account)
        for (String objectName : jsonMap.keySet()) {

            // Skip if object does not exist in schema
            if (!globalDescribe.containsKey(objectName)) {
                System.debug('Object does not exist: ' + objectName);
                continue;
            }

            // Get metadata and permissions for the parent object
            Schema.SObjectType parentType = globalDescribe.get(objectName);
            Schema.DescribeSObjectResult parentDescribe = parentType.getDescribe();

            // Skip if user doesn't have permission to create the object
            if (!parentDescribe.isCreateable()) {
                System.debug('No create permission for object: ' + objectName);
                continue;
            }

            // Get field map for parent object
            Map<String, Schema.SObjectField> parentFields = parentDescribe.fields.getMap();
            Map<String, Object> fieldData = (Map<String, Object>) jsonMap.get(objectName);

            // Create a new instance of the parent object
            SObject parentRecord = parentType.newSObject();

            // Populate normal fields (non-list values) of the parent record
            for (String fieldName : fieldData.keySet()) {
                Object fieldVal = fieldData.get(fieldName);

                // Skip if it's a list (which indicates child records)
                if (!(fieldVal instanceof List<Object>)) {
                    if (parentFields.containsKey(fieldName)) {
                        Schema.DescribeFieldResult fd = parentFields.get(fieldName).getDescribe();
                        if (fd.isCreateable()) {
                            parentRecord.put(fieldName, fieldVal);  // Set parent field
                        } else {
                            System.debug(' No create permission for field: ' + fieldName);
                        }
                    }
                }
            }

            // Try to insert parent record
            try {
                insert parentRecord;
                System.debug(' Inserted parent: ' + parentRecord);
                parentIds.put(objectName, parentRecord.Id);  // Save parent Id for later linking
            } catch (Exception e) {
                System.debug(' Error inserting parent: ' + e.getMessage());
                continue;
            }

            // Now process child record lists (fields with List<Object>)
            for (String fieldName : fieldData.keySet()) {
                Object fieldVal = fieldData.get(fieldName);

                // Only handle lists (assumed to be child records)
                if (fieldVal instanceof List<Object>) {

                    // Skip if the child object is not known
                    if (!globalDescribe.containsKey(fieldName)) {
                        System.debug(' Child object does not exist: ' + fieldName);
                        continue;
                    }

                    // Get metadata for child object
                    Schema.SObjectType childType = globalDescribe.get(fieldName);
                    Schema.DescribeSObjectResult childDescribe = childType.getDescribe();

                    // Check create permission for child
                    if (!childDescribe.isCreateable()) {
                        System.debug(' No create permission for child object: ' + fieldName);
                        continue;
                    }

                    // Get field map of child object
                    Map<String, Schema.SObjectField> childFields = childDescribe.fields.getMap();
                    List<Object> records = (List<Object>) fieldVal;

                    // Loop through each child record in the list
                    for (Object recordData : records) {
                        SObject childRecord = childType.newSObject();
                        Map<String, Object> recordMap = (Map<String, Object>) recordData;

                        // Set simple field values for the child record
                        for (String childField : recordMap.keySet()) {
                            if (childFields.containsKey(childField)) {
                                Schema.DescribeFieldResult fd = childFields.get(childField).getDescribe();
                                if (fd.isCreateable()) {
                                    childRecord.put(childField, recordMap.get(childField));  // Set child field
                                } else {
                                    System.debug(' No create permission for child field: ' + childField);
                                }
                            }
                        }

                        // 🔗 Link child to the parent dynamically
                        Boolean linked = false;

                        // Go through all fields of child object
                        for (String childFieldName : childFields.keySet()) {
                            Schema.DescribeFieldResult refDesc = childFields.get(childFieldName).getDescribe();

                            // Check if the field is a reference (lookup) field and createable
                            if (refDesc.getType() == Schema.DisplayType.REFERENCE && refDesc.isCreateable()) {

                                // Check all possible reference targets for that field
                                for (Schema.SObjectType refType : refDesc.getReferenceTo()) {
                                    String refObj = String.valueOf(refType);

                                    // If the referenced object matches the parent we inserted, set the Id
                                    if (parentIds.containsKey(refObj)) {
                                        childRecord.put(childFieldName, parentIds.get(refObj)); // Link parent ID
                                        linked = true;
                                        break;  // Exit reference match loop
                                    }
                                }
                            }

                            if (linked) break;  // Stop once linked
                        }

                        // Try to insert child record
                        try {
                            insert childRecord;
                            System.debug(' Inserted child record: ' + childRecord);
                        } catch (Exception e) {
                            System.debug('️ Skipped child record due to error: ' + e.getMessage());
                        }
                    }
                }
            }
        }
    }
}