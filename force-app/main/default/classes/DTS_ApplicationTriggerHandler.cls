/**
 * @description       : 
 * @author            : Chitty Priya (pc@munipaas.com)
 * @group             : 
 * @last modified on  : 06-03-2025
 * @last modified by  : MuniPaaS Corporation (AKM)
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   28-05-2025   Chitty Priya (pc@munipaas.com)   Initial Version
**/
public without sharing class DTS_ApplicationTriggerHandler extends MP_Common_TriggerHandler {
    private Map<Id, BusinessLicenseApplication> newSObject;
    private Map<Id, BusinessLicenseApplication> oldSObject;
    private List<BusinessLicenseApplication> newListSObject;
    private List<BusinessLicenseApplication> oldListSObject;
    private String thisObject = 'BusinessLicenseApplication';

    public DTS_ApplicationTriggerHandler() {
        this.newSObject = (Map<Id, BusinessLicenseApplication>) Trigger.newMap;
        this.oldSObject = (Map<Id, BusinessLicenseApplication>) Trigger.oldMap;
        this.newListSObject = (List<BusinessLicenseApplication>) Trigger.new;
        this.oldListSObject = (List<BusinessLicenseApplication>) Trigger.old;
        if (!Test.isRunningTest()) this.setMaxLoopCount(3); 
        if (Test.isRunningTest()) this.setMaxLoopCount(3); 
    }
    
    /***************************************
     * Override Functions
     ***************************************/

    public override void beforeInsert() {
        if (this.passControl(thisObject, 'beforeInsertCheck')) beforeInsertCheck();
    }

    public override void beforeUpdate() {
        if (this.passControl(thisObject, 'beforeUpdateCheck')) beforeUpdateCheck();
    }

    public override void afterUpdate() {
        if (this.passControl(thisObject, 'runAfterUpdate')) runAfterUpdate();
    }
    
    /***************************************
     * Private Functions
     ***************************************/

    //Method for generating the auto Application Number for BusinessLicenseApplication
    public void autoGenerateApplicationNumber(List<BusinessLicenseApplication> applicationsToProcess) {
        Set<Id> regulatoryAuthTypeIds = new Set<Id>();
        Map<Id, Integer> licenseIdApplicationCount = new Map<Id, Integer>();
        try {
            //Fetching the LicenseTypeIds from BusinessLicenseApplication object and storing it in set
            for(BusinessLicenseApplication applications : applicationsToProcess){
                if(applications.LicenseTypeId != null)
                    regulatoryAuthTypeIds.add(applications.LicenseTypeId); 
            }

            //Fetching the File Number Format of each LicenseTypeIds and storing it in map
            Map<Id, RegulatoryAuthorizationType> regulatoryTypeList = new Map<Id, RegulatoryAuthorizationType>([
                SELECT 
                Id
                , DTS_File_Number_Format__c 
                FROM RegulatoryAuthorizationType 
                WHERE DTS_File_Number_Format__c != null]);

            // if Same FileFormat is used by multiple regAuth types grouping them together
            Map<String,List<Id>> mapFormatWithRegAuthType = new Map<String,List<Id>>();  
            for(RegulatoryAuthorizationType regAuth : regulatoryTypeList.values()) {
                if(String.isBlank(regAuth.DTS_File_Number_Format__c)){
                    continue;
                }
                if(mapFormatWithRegAuthType.containsKey(regAuth.DTS_File_Number_Format__c)) {
                    List<Id> licenseTypes = mapFormatWithRegAuthType.get(regAuth.DTS_File_Number_Format__c);
                    licenseTypes.add(regAuth.Id);
                    mapFormatWithRegAuthType.put(regAuth.DTS_File_Number_Format__c, licenseTypes);
                } else {
                    mapFormatWithRegAuthType.put(regAuth.DTS_File_Number_Format__c, new List<Id> {regAuth.Id});
                }
            }
            system.debug('Test#'+JSON.serialize(mapFormatWithRegAuthType));

            //Fetching the no.of application per LicenseTypeId and storing it in list, in which application from current year
            List<AggregateResult> appplicationsCount = [
                            SELECT 
                            LicenseTypeId
                            , COUNT(Id) 
                            FROM BusinessLicenseApplication 
                            WHERE CreatedDate = THIS_YEAR 
                            AND LicenseTypeId != null
                            GROUP BY LicenseTypeId];

            //Looping to the list and adding the entries in the map
            for(AggregateResult applications : appplicationsCount)
            {
                licenseIdApplicationCount.put((Id)applications.get('LicenseTypeId'), (Integer)applications.get('expr0'));
            }
            system.debug('Test#'+JSON.serialize(licenseIdApplicationCount));
            //Looping to the List of LicenseTypeIds and also checking LicenseTypeId is not null and size of map > 0
            //Also checking map is hvaing key or not, checking regulatoryTypeList is not empty and has LicenseTypeId in it 
            for(BusinessLicenseApplication applications : newListSObject){ 
                if(applications.LicenseTypeId != null 
                && !regulatoryTypeList.isEmpty()
                && regulatoryTypeList.size() > 0
                && regulatoryTypeList.containsKey(applications.LicenseTypeId) ) {
                    
                    String format = regulatoryTypeList.get(applications.LicenseTypeId).DTS_File_Number_Format__c;
                    system.debug('Test#'+format);

                    List<Id> permitIdsWithSameFormat = mapFormatWithRegAuthType.get(format);
                    system.debug('Test#'+permitIdsWithSameFormat);
                    Integer count = 1;

                    for(Id permitId : permitIdsWithSameFormat){
                        count += licenseIdApplicationCount.get(permitId) == null ? 0 : licenseIdApplicationCount.get(permitId); 
                        system.debug('Test#'+count);
                    }
                    //Updating the count with 1 and storing back to the map
                    licenseIdApplicationCount.put(applications.LicenseTypeId,count);
                    
                    /*//Updating the count with 1 and storing back to the map
                    if(licenseIdApplicationCount.isEmpty()) {
                        licenseIdApplicationCount.put(applications.LicenseTypeId, 1);
                    } else {
                        licenseIdApplicationCount.put(applications.LicenseTypeId,licenseIdApplicationCount.get(applications.LicenseTypeId) + 1);
                    }*/
                    
                    //Taking the new count int the String varibale
                    String incrementedApplicationCount = String.valueOf(licenseIdApplicationCount.get(applications.LicenseTypeId));
                    String paddingValue = '0';

                    //Padding the 0's till string length is 4 if the count is less than 1000. E.x. count = 12, then paddedCount = 0012
                    String formattedApplicationCount = incrementedApplicationCount.leftPad(4,paddingValue);

                    //Formating the File Number Format with current year and incremented application count. E.x. File Number Format = SPC-{YYYY}-{0000} FormattedTo = SPC-2025-0012
                    String formattedFileNumber = regulatoryTypeList.get(applications.LicenseTypeId).DTS_File_Number_Format__c.replace('{YYYY}', String.valueOf(Date.today().year())).replace('{0000}', formattedApplicationCount);
                    
                    //Updating the File Number Format
                    applications.DTS_FileNumber__c = formattedFileNumber;
                    
                    // to add licensecount in existing map so that in trigger we get unique number even if 2 are submitted together
                    licenseIdApplicationCount.put(applications.LicenseTypeId, licenseIdApplicationCount.get(applications.LicenseTypeId) == null ? 1 : licenseIdApplicationCount.get(applications.LicenseTypeId)+1);
                }
            }

        } catch(Exception ex) {
            system.debug('Exception: '+ ex);
        }
    }

    public void beforeUpdateCheck() {
        List<BusinessLicenseApplication> submittedRecords = new List<BusinessLicenseApplication>();
        for (BusinessLicenseApplication newRec : newListSObject) {
            BusinessLicenseApplication oldRec = oldSObject.get(newRec.Id);
            if (newRec.Status == 'Submitted' && oldRec.Status != 'Submitted') {
                submittedRecords.add(newRec);
            }
        }

        if (!submittedRecords.isEmpty()) {
            autoGenerateApplicationNumber(submittedRecords);
        }
    }

    public void beforeInsertCheck() {
        List<BusinessLicenseApplication> submittedRecords = new List<BusinessLicenseApplication>();
        for (BusinessLicenseApplication app : newListSObject) {
            if (app.Status == 'Submitted') {
                submittedRecords.add(app);
            }
        }

        if (!submittedRecords.isEmpty()) {
            autoGenerateApplicationNumber(submittedRecords);
        }
    }

    public void runAfterUpdate() {
        milestoneCalculate();
        addSharingIfOwnerChanged();
    }
    
    public void milestoneCalculate() {
        try {
            List<BusinessLicenseApplication> changedStatusApps = new List<BusinessLicenseApplication>();
            for (BusinessLicenseApplication app : newListSObject) {
                BusinessLicenseApplication oldApp = oldSObject.get(app.Id);
                System.debug('Milestone app: ' + app.status);
                System.debug('Milestone oldApp: ' + oldApp.status);
                if (app.Status != oldApp.Status) {
                    changedStatusApps.add(app);
                }
            }
            if (!changedStatusApps.isEmpty()) {
                DTS_MilestoneCalculator.evaluateMilestones(changedStatusApps);
            }
        } catch (Exception ex) {
            System.debug('Error in milestoneCalculate: ' + ex.getMessage());
        }
    }

    public void addSharingIfOwnerChanged() {
        try {
            List<Id> applicationIds = new List<Id>();
            for (BusinessLicenseApplication newRec : newListSObject) {
                BusinessLicenseApplication oldRec = oldSObject.get(newRec.Id);
                if (newRec.ownerId != oldRec.ownerId) {
                    applicationIds.add(newRec.Id);
                }
            }
            Database.executeBatch(new DTS_BusinessApplicationShareBatch(applicationIds, 'ApplicationIds'));
        } catch (Exception ex) {
            System.debug('Error in milestoneCalculate: ' + ex.getMessage());
        }
    }
}