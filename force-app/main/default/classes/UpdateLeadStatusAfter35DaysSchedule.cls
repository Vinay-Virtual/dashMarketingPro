global class UpdateLeadStatusAfter35DaysSchedule implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
        UpdateLeadStatusAfter35DaysBatch b = new UpdateLeadStatusAfter35DaysBatch();
        database.executebatch(b,200);
    }
}
//System.schedule('UpdateLeadStatusAfter35DaysSchedule: At 10 AM Daily', '0 0 10 * * ?', new UpdateLeadStatusAfter35DaysSchedule());