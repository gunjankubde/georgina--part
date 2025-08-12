/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 04-02-2025
 * @last modified by  : MuniPaaS Corporation (AKM) 
 * Modifications Log
 * Ver   Date         Author                       Modification
 * 1.0   04-02-2025   MuniPaaS Corporation (AKM)   Initial Version
**/
public with sharing class DTS_BaseMapVFPageController {

    @AuraEnabled(cacheable=true)
    public static List<String> getTrustedDomains() {
        List<String> trustedDomains = new List<String>();

        for (CspTrustedSite site : [
            SELECT EndpointUrl
            FROM CspTrustedSite
            WHERE IsActive = true
        ]) {
            if (site.EndpointUrl != null) {
                trustedDomains.add(site.EndpointUrl.replaceAll('/+$', '')); // Remove trailing slash
            }
        }

        return trustedDomains;
    }

    public List<String> trustedOrigins { get; set; }

    public DTS_BaseMapVFPageController() {
        trustedOrigins = new List<String>();
        for (CspTrustedSite site : [
            SELECT EndpointUrl
            FROM CspTrustedSite
            WHERE IsActive = true
        ]) {
            if (site.EndpointUrl != null) {
                trustedOrigins.add(site.EndpointUrl.replaceAll('/+$', ''));
            }
        }
    }
}