global class UpdateContactTenantsCheckBoxSchedule implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
        // UpdateContactTenantsCheckBoxBatch b = new UpdateContactTenantsCheckBoxBatch ();
        UpdateContactPowerCheckBoxBatch b = new UpdateContactPowerCheckBoxBatch();
        database.executebatch(b,200);
    }
}
//System.schedule('UpdateContactPowerCheckBoxBatch: every 2 hours', '0 0 */2 * * ?', new UpdateContactPowerCheckBoxBatch());