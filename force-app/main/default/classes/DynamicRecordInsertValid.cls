public class DynamicRecordInsertValid {
    /**
     * Description : Dynamically inserts records (including children) from JSON input
     * Author:
     * CreatedDate :
     * Parameter: String jsonString - JSON formatted data representing sObject records
     * Return : void
     */
    
    public static void createRecord(String jsonString) {
        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(jsonString);
        Map<String, Schema.SObjectType> globalDescribe = Schema.getGlobalDescribe();
        Map<String, Id> parentIds = new Map<String, Id>();
        String parentObjectName = '';
        
        // Get parent object name
        for (String objectName : jsonMap.keySet()) {
            parentObjectName = objectName;
            break;
        }
        
        Schema.SObjectType parentType = globalDescribe.get(parentObjectName);
        Schema.DescribeSObjectResult parentDescribe = parentType.getDescribe();
        
        if (!parentDescribe.isCreateable()) {
            System.debug('No create permission for object: ' + parentObjectName);
            return;
        }
        
        Map<String, Schema.SObjectField> parentFields = parentDescribe.fields.getMap();
        Map<String, Object> fieldData = (Map<String, Object>) jsonMap.get(parentObjectName);
        Map<String, List<Object>> childDataMap = new Map<String, List<Object>>();
        
        // Create parent SObject
        SObject parentRecord = parentType.newSObject();
        
        for (String fieldName : fieldData.keySet()) {
            Object fieldVal = fieldData.get(fieldName);
            
            if (fieldVal instanceof List<Object>) {
                childDataMap.put(fieldName, (List<Object>) fieldVal);
                continue;
            }
            
            if (parentFields.containsKey(fieldName)) {
                Schema.DescribeFieldResult fieldDescribe = parentFields.get(fieldName).getDescribe();
                if (fieldDescribe.isCreateable()) {
                    Object formattedVal = getFormattedType(fieldDescribe, String.valueOf(fieldVal));
                    parentRecord.put(fieldName, formattedVal);
                }
            }
        }
        
        if (!parentRecord.getPopulatedFieldsAsMap().isEmpty()) {
            try {
                insert parentRecord;
                System.debug('Inserted parent: ' + parentRecord);
                parentIds.put(parentObjectName, parentRecord.Id);
            } catch (Exception ex) {
                System.debug('Error inserting parent: ');
                return;
            }
        }
        
        List<SObject> childrenToInsert = new List<SObject>();
        
        if (childDataMap.isEmpty()) {
            System.debug('No child objects found');
            return;
        }

        String childObjectName = '';
        for (String childName : childDataMap.keySet()) {
            childObjectName = childName;
            break;
        }

        if (!globalDescribe.containsKey(childObjectName)) {
            System.debug('Child object does not exist: ' + childObjectName);
            return;
        }

        Schema.SObjectType childType = globalDescribe.get(childObjectName);
        Schema.DescribeSObjectResult childDescribe = childType.getDescribe();
        
        if (!childDescribe.isCreateable()) {
            System.debug('No create permission for child object: ' + childObjectName);
            return;
        }
        
        Map<String, Schema.SObjectField> childFields = childDescribe.fields.getMap();
        List<Object> children = childDataMap.get(childObjectName);
        
        for (Object childObj : children) {
            Map<String, Object> childMap = (Map<String, Object>) childObj;
            SObject childRecord = childType.newSObject();
            
            for (String childField : childMap.keySet()) {
                if (childFields.containsKey(childField)) {
                    Schema.DescribeFieldResult fieldDescribe = childFields.get(childField).getDescribe();
                    if (fieldDescribe.isCreateable()) {
                        Object formattedVal = getFormattedType(fieldDescribe, String.valueOf(childMap.get(childField)));
                        childRecord.put(childField, formattedVal);
                    }
                }
            }
            
            if (checkIsLinked(childFields, parentIds, childRecord)) {
                childrenToInsert.add(childRecord);
            } else {
                System.debug('Child record not populated or not linked: ' + childRecord);
                continue;
            }
        }

        if (!childrenToInsert.isEmpty()) {
            Database.SaveResult[] results = Database.insert(childrenToInsert, false);
            for (Integer i = 0; i < results.size(); i++) {
                if (results[i].isSuccess()) {
                    System.debug('Inserted child record: ' + childrenToInsert[i]);
                } else {
                    System.debug('Error inserting child: ' + results[i].getErrors()[0].getMessage());
                }
            }
        }
    }

    public static Object getFormattedType(Schema.DescribeFieldResult fieldDescribe, String stringValue) {
        if (String.isBlank(stringValue)) {
            throw new IllegalArgumentException('Null or blank value is not allowed for field: ' + fieldDescribe.getName());
        }

        Schema.DisplayType dataType = fieldDescribe.getType();

        if (dataType == Schema.DisplayType.String) {
            return stringValue;
        } else if (dataType == Schema.DisplayType.Boolean) {
            return Boolean.valueOf(stringValue);
        } else if (dataType == Schema.DisplayType.Date) {
            return Date.valueOf(stringValue);
        } else if (dataType == Schema.DisplayType.DateTime) {
            return Datetime.valueOf(stringValue);
        } else if (dataType == Schema.DisplayType.ID) {
            return Id.valueOf(stringValue);
        } else if (dataType == Schema.DisplayType.Integer) {
            return Integer.valueOf(stringValue);
        } else if (dataType == Schema.DisplayType.Double ||
                   dataType == Schema.DisplayType.Currency ||
                   dataType == Schema.DisplayType.Percent) {
            return Double.valueOf(stringValue);
        } else if (dataType == Schema.DisplayType.Long) {
            return Long.valueOf(stringValue);
        } else if (dataType == Schema.DisplayType.Picklist) {
            List<String> picklistValues = new List<String>();
            for (Schema.PicklistEntry entry : fieldDescribe.getPicklistValues()) {
                picklistValues.add(entry.getValue());
            }
            if (picklistValues.contains(stringValue)) {
                return stringValue;
            } else {
                throw new IllegalArgumentException('Invalid picklist value "' + stringValue +
                    '". Allowed values: ' + String.join(picklistValues, ', '));
            }
        } else if (dataType == Schema.DisplayType.MultiPicklist) {
            List<String> picklistValues = new List<String>();
            for (Schema.PicklistEntry entry : fieldDescribe.getPicklistValues()) {
                picklistValues.add(entry.getValue());
            }
            List<String> selectedValues = stringValue.split(';');
            for (String val : selectedValues) {
                if (!picklistValues.contains(val.trim())) {
                    throw new IllegalArgumentException('Invalid multi-picklist value "' + val +
                        '". Allowed values: ' + String.join(picklistValues, ', '));
                }
            }
            return stringValue;
        }

        return stringValue;
    }

    // This method checks if the child is linked to a parent based on reference fields
    public static boolean checkIsLinked(Map<String, Schema.SObjectField> childFields, Map<String, Id> parentIds, SObject childRecord) {
        Boolean linked = false;

        for (String refField : childFields.keySet()) {
            Schema.DescribeFieldResult refDesc = childFields.get(refField).getDescribe();
            if (refDesc.getType() == Schema.DisplayType.REFERENCE && refDesc.isCreateable()) {
                for (Schema.SObjectType refType : refDesc.getReferenceTo()) {
                    String refObj = String.valueOf(refType);
                    if (parentIds.containsKey(refObj)) {
                        childRecord.put(refField, parentIds.get(refObj));
                        linked = true;
                        break;
                    }
                }
            }
            if (linked) break;
        }

        return linked;
    }
}