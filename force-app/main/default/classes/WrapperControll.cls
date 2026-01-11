public class WrapperControll {

    // Inner wrapper class
    public class wrapper {
        @AuraEnabled public String ChanceOfConflict { get; set; }
        @AuraEnabled public String CityCategory { get; set; }
        @AuraEnabled public String DealerAwareness { get; set; }
        @AuraEnabled public String ExistingDealerCount { get; set; }
        @AuraEnabled public String ProjectedCAGR { get; set; }
        @AuraEnabled public String OtherBrands { get; set; }
        @AuraEnabled public String ProjectedAnnualBusiness { get; set; }
        @AuraEnabled public String Region { get; set; }
        @AuraEnabled public String email { get; set; }
        @AuraEnabled public String company { get; set; }
        @AuraEnabled public Integer phoneValue { get; set; }
    }

    @AuraEnabled
    public static void sendWrapper(wrapper tempWrapper) {

        if (tempWrapper == null) {
            System.debug('Wrapper is null');
            return;
        }

        /* -------------------- WRAPPER → MAP -------------------- */
        Map<String, Object> wrapperMap =
            (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(tempWrapper));

        for (String key : wrapperMap.keySet()) {
            System.debug('WRAPPER KEY => ' + key + ' | VALUE => ' + wrapperMap.get(key));
        }

        /* -------------------- FETCH CMDT -------------------- */
        List<Lead_Score_Config__mdt> configs = [
            SELECT Category__c, PickList__c, Score__c, Manager__c
            FROM Lead_Score_Config__mdt
        ];

        /* -------------------- BUILD CATEGORY MAP -------------------- */
        Map<String, Map<String, Lead_Score_Config__mdt>> categoryMap =
            new Map<String, Map<String, Lead_Score_Config__mdt>>();

        for (Lead_Score_Config__mdt cfg : configs) {

            if (!categoryMap.containsKey(cfg.Category__c)) {
                Map<String, Lead_Score_Config__mdt> innerMap =
                    new Map<String, Lead_Score_Config__mdt>();
                categoryMap.put(cfg.Category__c, innerMap);
            }

            Map<String, Lead_Score_Config__mdt> innerMap =
                categoryMap.get(cfg.Category__c);

            innerMap.put(cfg.PickList__c, cfg);
        }

        /* -------------------- DEBUG CATEGORY MAP -------------------- */
        for (String categoryKey : categoryMap.keySet()) {
            System.debug('CATEGORY => ' + categoryKey);

            Map<String, Lead_Score_Config__mdt> tempInnerMap =
                categoryMap.get(categoryKey);

            for (String pickValue : tempInnerMap.keySet()) {
                Lead_Score_Config__mdt cfg = tempInnerMap.get(pickValue);
                System.debug(
                    'PICKLIST => ' + pickValue +
                    ' | SCORE => ' + cfg.Score__c +
                    ' | MANAGER => ' + cfg.Manager__c
                );
            }
        }

        /* -------------------- CALCULATE SCORE -------------------- */
        Integer leadScore = 0;
        String managerName = '';

        for (String category : wrapperMap.keySet()) {

            Object selectedValue = wrapperMap.get(category);
            system.debug('selectedValue' +selectedValue);

            if (selectedValue == null) {
                continue;
            }

            if (!categoryMap.containsKey(category)) {
                continue;
            }

            Map<String, Lead_Score_Config__mdt> relatedPickMap =
                categoryMap.get(category);

            if (!relatedPickMap.containsKey(String.valueOf(selectedValue))) {
                continue;
            }

            Lead_Score_Config__mdt matchedConfig =
                relatedPickMap.get(String.valueOf(selectedValue));

            if (category == 'Region') {
                managerName = matchedConfig.Manager__c;
            } else {
                if (matchedConfig.Score__c != null) {
                    leadScore = leadScore + Integer.valueOf(matchedConfig.Score__c);
                }
            }
        }

        System.debug('FINAL LEAD SCORE => ' + leadScore);
        System.debug('FINAL MANAGER => ' + managerName);
    }
}