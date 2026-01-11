@isTest
public class OppurtunityTriggerTest {
    @isTest
    public static void createRecord(){
        
        opportunity oppRecord = new opportunity();
        oppRecord.name = 'NewRecord';
        oppRecord.stageName = 'Prospecting';
        oppRecord.closeDate = system.today();
        oppRecord.amount = 200000; 
        Test.startTest();
        insert oppRecord;
        Test.stopTest();
        
        List<Opportunity> oppRecordList = [select id , description from opportunity where name = 'NewRecord' limit 1 ];
        System.assertEquals('hot', oppRecordList[0].Description);
        
    }
   

}