global class CreateMonthlySubscriptionInvoiceSchedule implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
        CreateMonthlySubscriptionInvoiceBatch b = new CreateMonthlySubscriptionInvoiceBatch();
        database.executebatch(b,200);
    }
}
//System.schedule('CreateMonthlySubscriptionInvoiceSchedule: every 15 of month', '0 0 8 15 * ? *', new CreateMonthlySubscriptionInvoiceSchedule());