public class SchemacheckPicklist {

    public static void createRecords() {
        String jsonString = '{"Account": {"Name": "Secure Account101", "Website": "example.com", "Type": "Customer", "Contact": [ {"FirstName": "John", "LastName": "Doe", "LeadSource": "Web"}, {"FirstName": "Jane", "LeadSource": "InvalidSource"}]}}';

        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(jsonString);
        Map<String, Schema.SObjectType> globalDescribe = Schema.getGlobalDescribe();
        Map<String, Id> parentIds = new Map<String, Id>();

        for (String objectName : jsonMap.keySet()) {
            if (!globalDescribe.containsKey(objectName)) {
                System.debug('Object does not exist: ' + objectName);
                continue;
            }

            Schema.SObjectType parentType = globalDescribe.get(objectName);
            Schema.DescribeSObjectResult parentDescribe = parentType.getDescribe();

            if (!parentDescribe.isCreateable()) {
                System.debug('No create permission for object: ' + objectName);
                continue;
            }

            Map<String, Schema.SObjectField> parentFields = parentDescribe.fields.getMap();
            Map<String, Object> fieldData = (Map<String, Object>) jsonMap.get(objectName);
            SObject parentRecord = parentType.newSObject();

            for (String fieldName : fieldData.keySet()) {
                Object fieldVal = fieldData.get(fieldName);

                if (!(fieldVal instanceof List<Object>)) {
                    if (parentFields.containsKey(fieldName)) {
                        Schema.DescribeFieldResult fd = parentFields.get(fieldName).getDescribe();
                        if (fd.isCreateable()) {
                            if (fd.getType() == Schema.DisplayType.Picklist) {
                                List<Schema.PicklistEntry> pickVals = fd.getPicklistValues();
                                Boolean isValid = false;
                                for (Schema.PicklistEntry entry : pickVals) {
                                    if (String.valueOf(fieldVal) == entry.getValue()) {
                                        isValid = true;
                                        break;
                                    }
                                }
                                if (isValid) {
                                    parentRecord.put(fieldName, fieldVal);
                                } else {
                                    System.debug('⚠️ Invalid picklist value for parent field: ' + fieldName + ' → ' + fieldVal);
                                }
                            } else {
                                parentRecord.put(fieldName, fieldVal);
                            }
                        }
                    }
                }
            }

            try {
                insert parentRecord;
                System.debug('✅ Inserted parent: ' + parentRecord);
                parentIds.put(objectName, parentRecord.Id);
            } catch (Exception e) {
                System.debug('❌ Error inserting parent: ' + e.getMessage());
                continue;
            }

            for (String fieldName : fieldData.keySet()) {
                Object fieldVal = fieldData.get(fieldName);

                if (fieldVal instanceof List<Object>) {
                    if (!globalDescribe.containsKey(fieldName)) {
                        System.debug('Child object does not exist: ' + fieldName);
                        continue;
                    }

                    Schema.SObjectType childType = globalDescribe.get(fieldName);
                    Schema.DescribeSObjectResult childDescribe = childType.getDescribe();

                    if (!childDescribe.isCreateable()) {
                        System.debug('No create permission for child object: ' + fieldName);
                        continue;
                    }

                    Map<String, Schema.SObjectField> childFields = childDescribe.fields.getMap();
                    List<Object> records = (List<Object>) fieldVal;

                    for (Object recordData : records) {
                        SObject childRecord = childType.newSObject();
                        Map<String, Object> recordMap = (Map<String, Object>) recordData;

                        for (String childField : recordMap.keySet()) {
                            if (childFields.containsKey(childField)) {
                                Schema.DescribeFieldResult fd = childFields.get(childField).getDescribe();
                                if (fd.isCreateable()) {
                                    Object val = recordMap.get(childField);

                                    if (fd.getType() == Schema.DisplayType.Picklist) {
                                        List<Schema.PicklistEntry> pickVals = fd.getPicklistValues();
                                        Boolean isValid = false;
                                        for (Schema.PicklistEntry entry : pickVals) {
                                            if (String.valueOf(val) == entry.getValue()) {
                                                isValid = true;
                                                break;
                                            }
                                        }
                                        if (isValid) {
                                            childRecord.put(childField, val);
                                        } else {
                                            System.debug('⚠️ Invalid picklist value for child field: ' + childField + ' → ' + val);
                                        }
                                    } else {
                                        childRecord.put(childField, val);
                                    }
                                }
                            }
                        }

                        Boolean linked = false;

                        for (String childFieldName : childFields.keySet()) {
                            Schema.DescribeFieldResult refDesc = childFields.get(childFieldName).getDescribe();

                            if (refDesc.getType() == Schema.DisplayType.REFERENCE && refDesc.isCreateable()) {
                                for (Schema.SObjectType refType : refDesc.getReferenceTo()) {
                                    String refObj = String.valueOf(refType);

                                    if (parentIds.containsKey(refObj)) {
                                        childRecord.put(childFieldName, parentIds.get(refObj));
                                        linked = true;
                                        break;
                                    }
                                }
                            }

                            if (linked) break;
                        }

                        try {
                            insert childRecord;
                            System.debug('✅ Inserted child record: ' + childRecord);
                        } catch (Exception e) {
                            System.debug('⚠️ Skipped child record due to error: ' + e.getMessage());
                        }
                    }
                }
            }
        }
    }
}