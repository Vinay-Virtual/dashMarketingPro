@isTest
public class GetPicklistValuesControllerTest {
    @isTest
    static void getPickListVal(){
        GetPicklistValuesController.getPickLists('Lead', 'Power Paring');
        GetPicklistValuesController.getPickLists('Lead', 'Bex Parking');
    }
}