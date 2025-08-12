/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Mon Jul 07 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Mon Jul 07 2025           Deep Desai                   Initial Version
 ***/

public with sharing class DTS_RATLookupController {
    private final static Integer MAX_RESULTS = 10;

    @AuraEnabled(Cacheable=true)
    public static List<MP_LookupSearchResult> search(String eType, String searchTerm, List<String> selectedIds) {
        System.debug('search START: ' + eType);
        List<MP_LookupSearchResult> results = new List<MP_LookupSearchResult>();
        if(etype == 'RegulatoryAuthorizationType') {
            results = searchRATs(searchTerm, selectedIds);
        }
        return results;
    }


    public static List<MP_LookupSearchResult> getRecentlyViewedRecords(String eType) {
        List<MP_LookupSearchResult> results = new List<MP_LookupSearchResult>();
        if(etype == 'RegulatoryAuthorizationType') {
            results = getRecentlyViewedRAT('RegulatoryAuthorizationType');
        }
        return results;
    }

    private static List<MP_LookupSearchResult> searchRATs(String searchTerm, List<String> selectedIds) {
         List<MP_LookupSearchResult> results = new List<MP_LookupSearchResult>();
        String fields = 'Id, Name ';
        List<RegulatoryAuthorizationType> rats = new List<RegulatoryAuthorizationType>();

        String SOSL_search_string = '';
        searchTerm += '*';
        SOSL_search_string = 'FIND \'' + String.escapeSingleQuotes(searchTerm) + '\''
        + ' IN ALL FIELDS'
        + ' RETURNING'
        //+ '   RegulatoryAuthorizationType( ' + fields + ' WHERE Id NOT IN :selectedIds)'
        + '   RegulatoryAuthorizationType( ' + fields + ')'
        + ' LIMIT :MAX_RESULTS';
        
        System.debug(SOSL_search_string);
        List<List<SObject>> searchResults = search.query(SOSL_search_string);
        System.debug(searchResults);
        rats = (List<RegulatoryAuthorizationType>) searchResults[0];
       

        for (RegulatoryAuthorizationType rat : rats) {
            results.add(
                new MP_LookupSearchResult(
                    rat.Id, 
                    'RegulatoryAuthorizationType', 
                    'standard:search', 
                    rat.Name,
                    rat.Name,
                    JSON.serialize(rat)
                )
                
            );
            
        }
             
        // Optionnaly sort all results on title
        results.sort();
        return results;
        

    }

    private static List<MP_LookupSearchResult> getRecentlyViewedRAT(String eType) {
            List<MP_LookupSearchResult> results = new List<MP_LookupSearchResult>();
        List<RecentlyViewed> recentRecords = [
            SELECT Id, Name, Type
            FROM RecentlyViewed
            WHERE Type =: eType
            ORDER BY LastReferencedDate DESC
            LIMIT :MAX_RESULTS
        ];

        list<Id> stIds = new list<Id>();

        for (RecentlyViewed recentRecord : recentRecords) {
            stIds.add(recentRecord.Id);
        }

         List<RegulatoryAuthorizationType> rats = [SELECT 
                                            Id, 
                                            Name
                                        FROM 
                                            RegulatoryAuthorizationType 
                                        WHERE 
                                            Id IN :stIds
                                        ORDER BY LastReferencedDate DESC];

        for (RegulatoryAuthorizationType rat : rats) {
            results.add(
                new MP_LookupSearchResult(
                    rat.Id, 
                    'RegulatoryAuthorizationType', 
                    'standard:search', 
                    rat.Name,
                    rat.Name,
                    JSON.serialize(rat)
                )
            );
        }
        
        return results;
    }
}