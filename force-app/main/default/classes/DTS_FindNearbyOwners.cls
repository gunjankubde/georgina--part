/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : 07-22-2025
 * @last modified by   : MuniPaaS Corporation (AKM)
 * Ver       Date                Author                    Modification
 * 1.0       Thu Jul 17 2025           Deep Desai                   Initial Version
 ***/
public with sharing class DTS_FindNearbyOwners {
    public class FlowOutput {
        @InvocableVariable(label='Parcel Owners' description='Parcel Owners')
        public List<DTS_ParcelOwnerService.DTS_ParcelOwner> parcelOwners;
        @InvocableVariable(label='CampaignID' description='New Campaign ID')
        public Id campaignId;
    }

    public class FlowInput {
        @InvocableVariable(label='Application Id')
        public Id applicationId;
        @InvocableVariable(label='Distance from Parcels')
        public string distance;
    }

    @InvocableMethod(label='Find Nearby Property Owners' description='Returns list of owners within buffer of a location')
    public static List<FlowOutput> findOwners(List<FlowInput> requests) {
        List<FlowOutput> fos = new List<FlowOutput>();
        for (FlowInput req : requests) {
            FlowOutput fo = new FlowOutput();
            
            BusinessLicenseApplication app = [
                SELECT Id, DTS_FileNumber__c 
                FROM BusinessLicenseApplication
                WHERE Id = :req.applicationId
                LIMIT 1
            ];
            
            List<DTS_ParcelOwnerService.DTS_ParcelOwner> owners = DTS_ParcelOwnerService.getParcelOwners(app.Id, req.distance);

            fo.parcelOwners = owners;
            Id campaignId = DTS_CampaignHelper.createCampaignWithMembers(
                'Properties within ' + req.distance +  'm - #' + app.DTS_FileNumber__c ,
                owners,
                app.Id
            );
            fo.campaignId = campaignId;

            fos.add(fo);
        }
        return fos;
    }
}