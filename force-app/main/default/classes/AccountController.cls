public class AccountController {
	@AuraEnabled(cacheable = true)
	public static list<account>  getAccount(){
		return [select id , name , rating from account limit 50];
		
	}

	@AuraEnabled(cacheable=true)
    public static List<Contact> getContact(Id recordId) {
    return [
        SELECT Id, Name, Email
        FROM Contact
        WHERE AccountId = :recordId
    ];
}
}