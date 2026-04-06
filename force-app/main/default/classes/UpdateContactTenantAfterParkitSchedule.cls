global class UpdateContactTenantAfterParkitSchedule implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
        UpdateContactTenantAfterParkitBatch b = new UpdateContactTenantAfterParkitBatch ();
        database.executebatch(b,200);
    }
}
//System.schedule('UpdateContactTenantAfterParkitSchedule: at 7 AM', '0 0 7 * * ?', new UpdateContactTenantAfterParkitSchedule());