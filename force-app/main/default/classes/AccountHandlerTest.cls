@isTest
public class AccountHandlerTest {
    @isTest
    public static void createAccountWithContact(){
        account accountRecord = new account();
        accountRecord.name = 'New Record';
        Test.StartTest();
        insert accountRecord;
        Test.StopTest();
         
    }

}