/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 06-03-2025
 * @last modified by  : MuniPaaS Corporation (AKM)
 * Modifications Log
 * Ver   Date         Author                       Modification
 * 1.0   06-03-2025   MuniPaaS Corporation (AKM)   Initial Version
**/
public with sharing class DTS_PublicApplicationPartiTriggerHandler extends MP_Common_TriggerHandler  {
    private Map<Id, PublicApplicationParticipant> newSObject;
    private Map<Id, PublicApplicationParticipant> oldSObject;
    private List<PublicApplicationParticipant> newListSObject;
    private List<PublicApplicationParticipant> oldListSObject;
    private String thisObject = 'PublicApplicationParticipant   ';

    public DTS_PublicApplicationPartiTriggerHandler() {
        this.newSObject = (Map<Id, PublicApplicationParticipant>) Trigger.newMap;
        this.oldSObject = (Map<Id, PublicApplicationParticipant>) Trigger.oldMap;
        this.newListSObject = (List<PublicApplicationParticipant>) Trigger.new;
        this.oldListSObject = (List<PublicApplicationParticipant>) Trigger.old;
        if (!Test.isRunningTest()) this.setMaxLoopCount(3); 
        if (Test.isRunningTest()) this.setMaxLoopCount(3); 
    }
    
    /***************************************
     * Override Functions
     ***************************************/

    public override void beforeInsert() {
   //     if (this.passControl(thisObject, 'beforeInsertCheck')) beforeInsertCheck();
    }

    public override void beforeUpdate() {
   //     if (this.passControl(thisObject, 'beforeUpdateCheck')) beforeUpdateCheck();
    }

    public override void afterUpdate() {
//if (this.passControl(thisObject, 'milestoneCalculate')) milestoneCalculate();
    }
    
    /***************************************
     * Private Functions
     ***************************************/

/*    public void autoGenerateApplicationNumber(List<BusinessLicenseApplication> applicationsToProcess) {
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
                WHERE Id IN : regulatoryAuthTypeIds
                AND DTS_File_Number_Format__c != null]);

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
        
            //Looping to the List of LicenseTypeIds and also checking LicenseTypeId is not null and size of map > 0
            //Also checking map is hvaing key or not, checking regulatoryTypeList is not empty and has LicenseTypeId in it 
            for(BusinessLicenseApplication applications : newListSObject){ 
                if(applications.LicenseTypeId != null 
                && !regulatoryTypeList.isEmpty()
                && regulatoryTypeList.size() > 0
                && regulatoryTypeList.containsKey(applications.LicenseTypeId) ) {
                    
                    //Updating the count with 1 and storing back to the map
                    if(licenseIdApplicationCount.isEmpty()) {
                        licenseIdApplicationCount.put(applications.LicenseTypeId, 1);
                    } else {
                        licenseIdApplicationCount.put(applications.LicenseTypeId,licenseIdApplicationCount.get(applications.LicenseTypeId) + 1);
                    }
                    
                    //Taking the new count int the String varibale
                    String incrementedApplicationCount = String.valueOf(licenseIdApplicationCount.get(applications.LicenseTypeId));
                    String paddingValue = '0';

                    //Padding the 0's till string length is 4 if the count is less than 1000. E.x. count = 12, then paddedCount = 0012
                    String formattedApplicationCount = incrementedApplicationCount.leftPad(4,paddingValue);

                    //Formating the File Number Format with current year and incremented application count. E.x. File Number Format = SPC-{YYYY}-{0000} FormattedTo = SPC-2025-0012
                    String formattedFileNumber = regulatoryTypeList.get(applications.LicenseTypeId).DTS_File_Number_Format__c.replace('{YYYY}', String.valueOf(Date.today().year())).replace('{0000}', formattedApplicationCount);
                    
                    //Updating the File Number Format
                    applications.DTS_FileNumber__c = formattedFileNumber;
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
    }*/
}