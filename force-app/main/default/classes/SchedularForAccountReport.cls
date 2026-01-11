public class SchedularForAccountReport implements Schedulable {
    
    public void execute(SchedulableContext SC){
        WeeklyAccountReportCreate newInstances = new WeeklyAccountReportCreate();
        Database.executeBatch(newInstances, 200);
            
    }

}