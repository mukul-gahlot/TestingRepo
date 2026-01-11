public class WrapperOperation {
    
    // Inner wrapper class
    public class Wrapper {
        public List<Account> accountList;
        public List<Contact> contactList;
        public List<Boolean> booleanList;
    }

    // Static method to create and populate wrapper
    public static void WrapperMethod() {
        // Create instance of wrapper
        Wrapper tempWrapper = new Wrapper();

        // Fetch some Account and Contact records
        List<Account> accountRecordList = [SELECT Id, Name FROM Account LIMIT 10];
        List<Contact> contactRecordList = [SELECT Id, LastName FROM Contact LIMIT 10];

        // Create and populate boolean list
        List<Boolean> booleanRecordList = new List<Boolean>{true, false};

        // Assign values to wrapper instance
        tempWrapper.accountList = accountRecordList;
        tempWrapper.contactList = contactRecordList;
        tempWrapper.booleanList = booleanRecordList;

        // Debug output — just print the wrapper instance
        System.debug('Wrapper contents: ' + tempWrapper);
    }
}