public class DynamicRecordInsert {

    public static void createRecord(String jsonString) {
        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(jsonString);
        Map<String, Schema.SObjectType> globalDescribe = Schema.getGlobalDescribe();
        Map<String, Id> parentIds = new Map<String, Id>();

        String parentObjectName = '';
        Map<String, Object> parentFieldData = null;

        // Extract parent object (assumed only one object that’s not a list)
        for (String objName : jsonMap.keySet()) {
            Object val = jsonMap.get(objName);
            if (val instanceof Map<String, Object>) {
                parentObjectName = objName;
                parentFieldData = (Map<String, Object>) val;
                break;
            }
        }

        if (String.isBlank(parentObjectName) || parentFieldData == null) {
            System.debug('No valid parent object found.');
            return;
        }

        if (!globalDescribe.containsKey(parentObjectName)) {
            System.debug('Parent object not found: ' + parentObjectName);
            return;
        }

        Schema.SObjectType parentType = globalDescribe.get(parentObjectName);
        Schema.DescribeSObjectResult parentDescribe = parentType.getDescribe();

        if (!parentDescribe.isCreateable()) {
            System.debug('No create permission for parent object: ' + parentObjectName);
            return;
        }

        Map<String, Schema.SObjectField> parentFields = parentDescribe.fields.getMap();
        SObject parentRecord = parentType.newSObject();

        Map<String, List<Object>> childDataMap = new Map<String, List<Object>>();

        // Populate parent fields and collect child sections
        for (String fieldName : parentFieldData.keySet()) {
            Object val = parentFieldData.get(fieldName);

            if (val instanceof List<Object>) {
                childDataMap.put(fieldName, (List<Object>) val);
                continue;
            }

            if (parentFields.containsKey(fieldName)) {
                Schema.DescribeFieldResult fieldDescribe = parentFields.get(fieldName).getDescribe();
                if (fieldDescribe.isCreateable()) {
                    Object formattedVal = getFormattedType(fieldDescribe, String.valueOf(val));
                    parentRecord.put(fieldName, formattedVal);
                }
            }
        }

        if (parentRecord.getPopulatedFieldsAsMap().isEmpty()) {
            System.debug('Skipped parent record: missing required fields');
            return;
        }

        try {
            insert parentRecord;
            System.debug('Inserted parent: ' + parentRecord);
            parentIds.put(parentObjectName, parentRecord.Id);
        } catch (Exception e) {
            System.debug('Error inserting parent: ' + e.getMessage());
            return;
        }

        // Now handle all children
        List<SObject> childToInsert = new List<SObject>();

        for (String childObjName : childDataMap.keySet()) {
            if (!globalDescribe.containsKey(childObjName)) {
                System.debug('Child object not found: ' + childObjName);
                continue;
            }

            Schema.SObjectType childType = globalDescribe.get(childObjName);
            Schema.DescribeSObjectResult childDescribe = childType.getDescribe();

            if (!childDescribe.isCreateable()) {
                System.debug('No create permission for child object: ' + childObjName);
                continue;
            }

            Map<String, Schema.SObjectField> childFields = childDescribe.fields.getMap();
            List<Object> children = childDataMap.get(childObjName);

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

                // Link to parent using reference field
                Boolean linked = false;
                for (String refField : childFields.keySet()) {
                    Schema.DescribeFieldResult refDescribe = childFields.get(refField).getDescribe();
                    if (refDescribe.getType() == Schema.DisplayType.REFERENCE && refDescribe.isCreateable()) {
                        for (Schema.SObjectType refType : refDescribe.getReferenceTo()) {
                            if (parentIds.containsKey(String.valueOf(refType))) {
                                childRecord.put(refField, parentIds.get(String.valueOf(refType)));
                                linked = true;
                                break;
                            }
                        }
                    }
                    if (linked) break;
                }

                if (linked && !childRecord.getPopulatedFieldsAsMap().isEmpty()) {
                    childToInsert.add(childRecord);
                } else {
                    System.debug('Skipped child record: missing required fields or no parent link');
                }
            }
        }

        if (!childToInsert.isEmpty()) {
            Database.SaveResult[] results = Database.insert(childToInsert, false);
            for (Integer i = 0; i < results.size(); i++) {
                if (results[i].isSuccess()) {
                    System.debug('Inserted child record: ' + childToInsert[i]);
                } else {
                    for (Database.Error err : results[i].getErrors()) {
                        System.debug('Child insert failed: ' + err.getMessage());
                    }
                }
            }
        }
    }

    public static Object getFormattedType(Schema.DescribeFieldResult fieldDescribe, String stringValue) {
        if (String.isBlank(stringValue)) {
            throw new IllegalArgumentException('Null or blank value is not allowed for field: ' + fieldDescribe.getName());
        }

        Schema.DisplayType dataType = fieldDescribe.getType();

        if (dataType == Schema.DisplayType.String) return stringValue;
        if (dataType == Schema.DisplayType.Boolean) return Boolean.valueOf(stringValue);
        if (dataType == Schema.DisplayType.Date) return Date.valueOf(stringValue);
        if (dataType == Schema.DisplayType.DateTime) return Datetime.valueOf(stringValue);
        if (dataType == Schema.DisplayType.Integer) return Integer.valueOf(stringValue);
        if (dataType == Schema.DisplayType.Long) return Long.valueOf(stringValue);
        if (dataType == Schema.DisplayType.Double || dataType == Schema.DisplayType.Currency || dataType == Schema.DisplayType.Percent) return Double.valueOf(stringValue);

        if (dataType == Schema.DisplayType.Picklist || dataType == Schema.DisplayType.MultiPicklist) {
            List<String> allowed = new List<String>();
            for (Schema.PicklistEntry entry : fieldDescribe.getPicklistValues()) {
                allowed.add(entry.getValue());
            }

            if (dataType == Schema.DisplayType.Picklist) {
                if (allowed.contains(stringValue)) return stringValue;
                throw new IllegalArgumentException('Invalid picklist value "' + stringValue + '". Allowed: ' + String.join(allowed, ', '));
            } else {
                List<String> selected = stringValue.split(';');
                for (String val : selected) {
                    if (!allowed.contains(val.trim())) {
                        throw new IllegalArgumentException('Invalid multi-picklist value "' + val + '". Allowed: ' + String.join(allowed, ', '));
                    }
                }
                return stringValue;
            }
        }

        return stringValue;
    }
}