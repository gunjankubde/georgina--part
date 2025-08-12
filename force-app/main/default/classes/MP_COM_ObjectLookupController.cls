/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 04-01-2024
 * @last modified by  : MuniPaaS Corporation
 * Modifications Log
 * Ver   Date         Author                 Modification
 * 1.0   04-01-2024   MuniPaaS Corporation   Initial Version
**/
public with sharing class MP_COM_ObjectLookupController {

    private final static Integer MAX_RESULTS = 5;

    @AuraEnabled(Cacheable=true)
    public static List<MP_COM_LookupSearchResult> search(String objectName, String displayWhichField, String outputWhichValue, String searchTerm, List<String> objectIdList, Integer newRecordCounter) {
        List<MP_COM_LookupSearchResult> results = new List<MP_COM_LookupSearchResult>();
        Set<String> fieldsToQuerySet = new Set<String>{
                displayWhichField, outputWhichValue
        };
        String fieldsToQuery = String.join(new List<String>(fieldsToQuerySet), ',');
        if ((objectName != null && displayWhichField != null && displayWhichField != null && outputWhichValue != null && searchTerm != null) || objectIdList != null) {
            String myQuery;
            if (objectIdList == null || objectIdList.size() == 0) {
                myQuery = 'SELECT ' + String.escapeSingleQuotes(fieldsToQuery) +
                        ' FROM ' + String.escapeSingleQuotes(objectName) +
                        ' WHERE ' + String.escapeSingleQuotes(displayWhichField) + ' LIKE \'%' + String.escapeSingleQuotes(searchTerm) + '%\' LIMIT ' + MAX_RESULTS;
            } else {
                myQuery = 'SELECT ' + String.escapeSingleQuotes(fieldsToQuery) +
                        ' FROM ' + String.escapeSingleQuotes(objectName) +
                        ' WHERE Id IN :objectIdList';
            }

            System.debug('myQuery   ' + myQuery);
            List<SObject> allRecords = Database.query(myQuery);
            
            for (SObject curObject : allRecords) {
                results.add(new MP_COM_LookupSearchResult((String) curObject.get(outputWhichValue), objectName, 'standard:' + (objectName.contains('__') ? 'default' : objectName.toLowerCase()), (String) curObject.get(displayWhichField), ''));
            }
        }

        return results;
    }
}