global class MergeAndRemoveDuplicateContactSchedule implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
        MergeAndRemoveDuplicateContactBatch b = new MergeAndRemoveDuplicateContactBatch();
        database.executebatch(b,200);
    }
}
//System.schedule('MergeAndRemoveDuplicateContactSchedule: every 3 hours', '0 0 */3 * * ?', new MergeAndRemoveDuplicateContactSchedule());