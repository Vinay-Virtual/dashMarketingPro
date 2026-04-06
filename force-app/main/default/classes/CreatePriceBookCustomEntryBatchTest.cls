@isTest
public class CreatePriceBookCustomEntryBatchTest {
    @testSetup
    static void setup() {
        ID standardPBID = Test.getStandardPricebookId();
        
        Product2 pro = new Product2();
        pro.Name = 'Test Product3';
        pro.isActive = true;
        INSERT pro;
        
        PriceBookEntry pbe2 = new PriceBookEntry();
        pbe2.UnitPrice = 33;
        pbe2.Pricebook2Id = standardPBID;
        pbe2.Product2Id = pro.Id;
        INSERT pbe2;
        
        /*PriceBookEntry pbe1 = new PriceBookEntry();
        pbe1.UnitPrice = 51;
        pbe1.Pricebook2Id = standardPBID;
        pbe1.Product2Id = pro.Id;
        INSERT pbe1;*/
    }
	@isTest
    static void updateAccTest(){
        Test.startTest();
        /*CreatePriceBookCustomEntryBatch be = new CreatePriceBookCustomEntryBatch();
		database.executeBatch(be);*/
        CreatePriceBookCustomEntrySchedulable abs= new CreatePriceBookCustomEntrySchedulable();
		String jobId = System.schedule('Account Updater: at 15 mins', '0 15 * * * ?', abs);
		abs.execute(null);
        Test.stopTest();
    }
}