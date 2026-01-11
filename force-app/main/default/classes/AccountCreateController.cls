public class AccountCreateController {
    public static void CreateAccount(List<Account> accountRecordlist){
        List<contact> contactRecordList = new List<contact>();
        for(account accountRecord : accountRecordlist){
            contact contactRecord = new contact();
            contactRecord.Firstname = 'New Record';
            contactRecord.LastName = 'New Last Record';
            contactRecord.accountId = accountRecord.id;
            contactRecordList.add(contactRecord);   
        }
        insert contactRecordList;
    }
    

}