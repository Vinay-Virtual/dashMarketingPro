global class ConvertLeadForMobileTransactionSchedule implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
        //ConvertLeadForMobileTransactionBatch b = new ConvertLeadForMobileTransactionBatch();
        CreateAccountAndAssignedInContactBatch b = new CreateAccountAndAssignedInContactBatch();
        database.executebatch(b,200);
    }
}
//System.schedule('ConvertLeadForMobileTransactionSchedule: at 6 AM', '0 0 6 * * ?', new ConvertLeadForMobileTransactionSchedule());