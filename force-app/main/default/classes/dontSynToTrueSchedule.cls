global class dontSynToTrueSchedule implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
       dontSynToTrueForBlankConEmailBatch b = new dontSynToTrueForBlankConEmailBatch();
        database.executebatch(b,200);
    }
}
//System.schedule('dontSynToTrueSchedule: At 11 AM Daily', '0 0 11 * * ?', new dontSynToTrueSchedule());