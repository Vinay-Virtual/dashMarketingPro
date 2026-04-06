global class UpdateContactTenantAfterMaxioABSchedule implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
        UpdateContactTenantAfterMaxioABBatch b = new UpdateContactTenantAfterMaxioABBatch ();
        database.executebatch(b,200);
    }
}
//System.schedule('UpdateContactTenantAfterMaxioABSchedule: at 15 mins', '0 15 * * * ?', new UpdateContactTenantAfterMaxioABSchedule());