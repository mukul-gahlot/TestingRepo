public class GetWrapperObject {
    public static void GetWrapper() {
        // Get the wrapper object from the WrapperClass
        WrapperClass.Wrapper wrapperElement = WrapperClass.wrapperMethod();
        System.debug(wrapperElement);

        // Store individually in variables
        List<Account> accList = wrapperElement.accountList;
        List<Contact> conList = wrapperElement.contactList;
        String accName = wrapperElement.name;
        Id recId = wrapperElement.recordId;

        // Debug individual fields
        System.debug(accList);
        System.debug(conList);
        System.debug(accName);
        System.debug(recId);
    }
}