public class WrapperClass {
    
    public class Wrapper {
        public List<Account> accountList;
        public List<Contact> contactList;
        public String name;
        public Id recordId;
    }

    public static Wrapper wrapperMethod() {
        // Query records
        List<Account> accountRecordList = [SELECT Id, Name FROM Account LIMIT 1];
        List<Contact> contactRecordList = [SELECT Id, Name FROM Contact LIMIT 1];

        // Create instance of Wrapper
        Wrapper wrapperObj = new Wrapper();
        wrapperObj.accountList = accountRecordList;
        wrapperObj.contactList = contactRecordList;
        wrapperObj.name = accountRecordList.isEmpty() ? null : accountRecordList[0].Name;
        wrapperObj.recordId = contactRecordList.isEmpty() ? null : contactRecordList[0].Id;

        // Store individually in variables
        List<Account> accList = wrapperObj.accountList;
        List<Contact> conList = wrapperObj.contactList;
        String accName = wrapperObj.name;
        Id recId = wrapperObj.recordId;

        // Debug individual fields
        System.debug(accList);
        System.debug(conList);
        System.debug(accName);
        System.debug(recId);

        return wrapperObj;
    }
}