public class MapProblem {

    public static void getRelatedList() {
        // Query accounts with their related contacts
        List<Account> accountList = [
            SELECT Id, Name,
                (SELECT Id, Name FROM Contacts)
            FROM Account
            LIMIT 5
        ];

        // Map<AccountId, List<Contact>>
        Map<Id, List<Contact>> accountContactMap = new Map<Id, List<Contact>>();

        for (Account accountRecord : accountList) {
            // If Contacts is null, use empty list
            List<Contact> contactList = accountRecord.Contacts != null
                ? accountRecord.Contacts
                : new List<Contact>();

            accountContactMap.put(accountRecord.Id, contactList);
        }

        System.debug(accountContactMap);
    }
}