@isTest
public class DTS_LookupContainerControllerTest {

    @TestSetup
    static void makeData(){
        // Step 1: Create a RegulatoryAuthorizationType with a valid file number format
        RegulatoryAuthorizationType rat = new RegulatoryAuthorizationType(
            Name = 'Sample Plan Amendment',
            DTS_File_Number_Format__c = 'LIC-{YYYY}-{0000}'
        );
        insert rat;

        RegulatoryAuthorizationType rat1 = new RegulatoryAuthorizationType(
            Name = 'Sample Test Type',
            DTS_File_Number_Format__c = 'LIC-{YYYY}-{0000}'
        );
        insert rat1;
        system.debug('logLevel ' + rat.Name + '  ' + rat1.Name);
    }

    @IsTest
    static void testSearch() {        
        List<MP_LookupSearchResult> found = DTS_LookupContainerController.search(
            'RegulatoryAuthorizationType', 
            'Sample', 
            new List<String>()
        );
    }


    @IsTest
    static void testGetRecentlyViewedRecords() {        
        List<MP_LookupSearchResult> found = DTS_LookupContainerController.getRecentlyViewedRecords('RegulatoryAuthorizationType');
        //System.assertEquals(2, DTS_LookupContainerController.getRecentlyViewedRecords('RegulatoryAuthorizationType').size());
    }

    @isTest
    static void buildRATSearchResultsTest() {
        Test.startTest();
        List<MP_LookupSearchResult> results = DTS_LookupContainerController.buildRATSearchResults([SELECT Id, Name FROM RegulatoryAuthorizationType]);
        Test.stopTest();
        System.assertEquals(2, results.size());
    }
}