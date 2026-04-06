global class CreatePriceBookCustomEntrySchedulable implements Schedulable {
   /*global static void scheduleMe()
     {
        CreatePriceBookCustomEntrySchedulable msc = new CreatePriceBookCustomEntrySchedulable();
        String sch = '0 01 * * * ?'; // base this on mode or whatever your params are
        String jobID = system.schedule('Create Price Book Custom Entry', sch, msc);
     }*/
    
	global void execute(SchedulableContext ctx) {
        List<PriceBook_Entry_Custom__c> pp = [SELECT Id FROM PriceBook_Entry_Custom__c];
		DELETE pp;
        DateTime creDat = Datetime.now().addMinutes(-15);
        List<PricebookEntry> bookEntry = [SELECT Id, UnitPrice, Pricebook2.Name, Name,Pricebook2.Parking_Location__c FROM PricebookEntry];
        List<PriceBook_Entry_Custom__c> insertPE = new List<PriceBook_Entry_Custom__c>();
        if(bookEntry.size()>0){
            for(PricebookEntry pe: bookEntry){
                PriceBook_Entry_Custom__c pec = new PriceBook_Entry_Custom__c();
                pec.PriceBook_Entry_Id__c = pe.Id;
                pec.UnitPrice__c = pe.UnitPrice;
                pec.PriceBook_Name__c = pe.Pricebook2.Name;
                pec.Product_Name__c = pe.Name;
                pec.PriceBook_Parking_Location__c = pe.Pricebook2.Parking_Location__c;
				pec.Tenant_Name__c = 'Olympia parking';
                insertPE.add(pec);
            }
            if(insertPE.size()>0){
                INSERT insertPE;
            }
    	}
        /*CreatePriceBookCustomEntryBatch be = new CreatePriceBookCustomEntryBatch();
		database.executeBatch(be);*/
	}
}
//System.schedule('Account Updater: at 15 mins', '0 15 * * * ?', new CreatePriceBookCustomEntrySchedulable());