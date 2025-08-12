public with sharing class MP_TestDataCollector {
    public static RegulatoryAuthorizationType createRegulatoryAuthorizationType(String name, String applicationType){
        RegulatoryAuthorizationType regulationAuth = new RegulatoryAuthorizationType();
        regulationAuth.Name = name;
        regulationAuth.RegulatoryAuthCategory = applicationType;
        insert regulationAuth;
        return regulationAuth;
    }

    public static BusinessLicenseApplication createBusinessLicenseApplication(String name, String applicationType, String status){
        RegulatoryAuthorizationType authorityType = createRegulatoryAuthorizationType(name,applicationType);
        BusinessLicenseApplication bla = new BusinessLicenseApplication();
        bla.LicenseTypeId = authorityType.Id;
        bla.appliedDate = Datetime.now();
        bla.Category = applicationType;
        bla.Status = status;
        insert bla;
        return bla;
    }

    public static DTS_RegAuthTypeDependency__c createRegAuthTypeDependency(String regAuthName, String dependentAuthName, String assignedTo){
        List<RegulatoryAuthorizationType> parentAuth = [select id from RegulatoryAuthorizationType where name = :regAuthName];  
        List<RegulatoryAuthorizationType> dependentAuthList = [select id from RegulatoryAuthorizationType where name = :dependentAuthName];    
        DTS_RegAuthTypeDependency__c item = new DTS_RegAuthTypeDependency__c();
        item.ParentRegulatoryAuthType__c = parentAuth[0].id;
        item.DTS_AssignedTo_Applicant_Type__c = assignedTo;
        item.DependentRegAuthType__c = dependentAuthList[0].id;
        insert item;
        return item;
    }

    public static Contact makeContact(string testname){

        Account myAccount = new Account();
        myAccount.Name = testname;
        myAccount.Phone = getRandomInteger(9);
        insert myAccount;

        Contact myContact = new Contact();
        myContact.FirstName = testname;
        myContact.LastName = testname;
        myContact.AccountId = myAccount.Id;
        myContact.Phone = getRandomInteger(9);
        insert myContact; 
        return myContact;
    }

    private static String getRandomInteger(Integer i) {
        final String chars = '0987654321';
        String randStr = '';
        while (randStr.length() < i) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx+1);
        }
        return randStr;
    }
}