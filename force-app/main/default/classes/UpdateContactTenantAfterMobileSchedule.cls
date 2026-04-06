global class UpdateContactTenantAfterMobileSchedule implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
        UpdateContactTenantAfterMobileTrsnsBatch b = new UpdateContactTenantAfterMobileTrsnsBatch ();
        database.executebatch(b,200);
    }
}
//System.schedule('UpdateContactTenantAfterMobileTrsnsBatch: at 5 AM daily', '0 0 5 * * ?', new UpdateContactTenantAfterMobileSchedule());