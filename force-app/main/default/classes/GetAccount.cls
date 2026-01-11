public class GetAccount {
    @AuraEnabled(cacheable=true)
    public static account accountField(string recordid){
        account accountRecord = [select id , name , rating from account where id = :recordid limit 1 ];
        return accountRecord;
    }

}