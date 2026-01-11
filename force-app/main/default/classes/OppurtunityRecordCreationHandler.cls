public class OppurtunityRecordCreationHandler {
    public static void OppurtunityRecordCreation(List<opportunity> oppRecordList){
        for(opportunity oppRecord : oppRecordList){
            if (oppRecord.amount != null && oppRecord.amount >=100000 && oppRecord.amount<= 500000){
                oppRecord.Description = 'Hot';
            }
        }
        Update oppRecordList;
    }

}