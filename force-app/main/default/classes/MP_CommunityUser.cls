/**
 * 
 * Copyright (c) 2022, MuniPaaS Corporation, All rights reserved.
 * 
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions 
 * are met:
 * 
 *  - Redistributions of source code must retain the above copyright 
 *    notice, this list of conditions and the following disclaimer.
 *  - Redistributions in binary form must reproduce the above copyright 
 *    notice, this list of conditions and the following disclaimer in 
 *    the documentation and/or other materials provided with the 
 *    distribution.
 *  - Neither the name of MuniPaaS Corporation nor the names of its 
 *    contributors may be used to endorse or promote products derived 
 *    from this software without specific prior written permission.
 * 
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS 
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT 
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR 
 * A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT 
 * OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, 
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT 
 * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, 
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY 
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT 
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE 
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 * 
 * @description       : 
 * @author            : Anesh Mistry (anesh@akmware.com)
 * @group             : 
 * @last modified on  : 02-09-2023
 * @last modified by  : Anesh Mistry (anesh@akmware.com)
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   07-03-2021   Anesh Mistry (anesh@akmware.com)   Initial Version
 * 2.0   23-01-2024   Navin Waghwani (nw@munipaas.com)   Added new constructor to pass mobile phone from Self Register from Portal
**/
public class MP_CommunityUser {

    @AuraEnabled public string contactId;
    @AuraEnabled public string accountId;
    @AuraEnabled public string userId;
    @AuraEnabled public string lastname;
    @AuraEnabled public string firstname;
    @AuraEnabled public string username;
    @AuraEnabled public string email;
    @AuraEnabled public string profileId;
    @AuraEnabled public string UID;
    @AuraEnabled public string street;
    @AuraEnabled public string city;
    @AuraEnabled public string province;
    @AuraEnabled public string postal;
    @AuraEnabled public string country;
    @AuraEnabled public string mobile;
    @AuraEnabled public string logintype;

    private final Long CURRENT_TIME = Datetime.now().getTime();
    private String EXTERNAL_USER_PROFILE = MP_SiteLoginUtilities.getMunipaasSettingStringByName('External_User_Profile');
    private String INTERNAL_USER_PROFILE = MP_SiteLoginUtilities.getMunipaasSettingStringByName('Internal_User_Profile');
    private String USER_TIMEZONE = MP_SiteLoginUtilities.getMunipaasSettingStringByName('Default_External_User_Timezone');
    
    public MP_CommunityUser() {}

    public MP_CommunityUser(String e) {
        init(e, null, null);
    }

    public MP_CommunityUser(String e, String f, String l) {
        init(e, f, l);
    }
    
    // Added on 23/Jan/2024
    public MP_CommunityUser(String e, String f, String l, String m) {
        init(e, f, l);
        mobile = m;
    }

    
    public MP_CommunityUser(Auth.UserData data) {
        init(data.email, data.firstName, data.lastName);
        username = data.username;
    }

    private void init (String e, String f, String l) {

        List < User > lstUser           = [SELECT Id, Email, UserName, AccountId, ContactId     FROM User       WHERE UserName =: e and IsActive = true LIMIT 1];
        List < Account > lstAccount     = [SELECT Id, PersonEmail, PersonContactId, UID__c      FROM Account    WHERE isPersonAccount = true AND PersonEmail =: e LIMIT 1];
        List < Contact > lstContact     = [SELECT Id, Email, AccountID                          FROM Contact    WHERE Email =: e LIMIT 1];
        Profile p = [SELECT Id FROM Profile WHERE Name = :EXTERNAL_USER_PROFILE LIMIT 1];

        if (!lstUser.isEmpty() && e != null) {
            userId = lstUser[0].Id;
            accountId = lstUser[0].AccountId;
            contactId = lstUser[0].ContactId;
        } else if (!lstAccount.isEmpty() && e != null) {
            userId = null;
            accountId = lstAccount[0].Id;
            contactId = lstAccount[0].PersonContactId;
        } else if (!lstContact.isEmpty() && e != null) {
            userId = null;
            accountId = lstContact[0].AccountId;
            contactId = lstContact[0].Id;
        }
        email = e;
        username = e;
        profileId = p.Id;
        firstname = f;
        lastname = l;
    }

    @AuraEnabled public string communityNickname {
        get {
            //String nickname;
            //nickname = (firstname != null && firstname.length() > 0) ? firstname + ' ' + lastname  + ' ' + UID : lastname + ' ' + UID;
            return email;
        }
        set ;
    }

    @AuraEnabled public string alias {
        get {
            String ret = UID;
            if (ret == null ) {
                ret =  String.valueOf(Datetime.now().getTime()).left(8);
            }
            return ret;
        }
        set ;
    }

    @AuraEnabled public string emailEncodingKey {
        get { return 'UTF-8';  }
        set ;
    }

    @AuraEnabled public string languagelocalekey {
        get { return 'en_US';  }
        set ;
    }

    @AuraEnabled public string localesidkey {
        get { return 'en_US';  }
        set ;
    }

    @AuraEnabled public string timeZoneSidKey {
        get { return USER_TIMEZONE;  }
        set ;
    }
   
    @AuraEnabled public User getUserRecord() {
        User u = new User();
        u.username = username;
        u.email = email;
        u.CommunityNickname = communityNickname;
        u.lastName = lastName;
        u.firstName = firstName;
        u.alias = alias;
        u.languagelocalekey = languagelocalekey;
        u.localesidkey = localesidkey;
        u.emailEncodingKey = emailEncodingKey;
        u.timeZoneSidKey = timeZoneSidKey;
        u.profileId = profileId;
        u.Phone = mobile;
        u.Street = street;
        u.contactId = contactId;
        u.City = city;
        u.State = province;
        u.PostalCode = postal;
        u.Country = country;
        //u.UserPermissionsMarketingUser = false;
        //u.UserPermissionsInteractionUser = false;
        system.debug('getUserRecord : u = ' + u );
        return u;
    }

    @AuraEnabled public Boolean getCheckCanCreate() {
        return (email != null && lastname != null && firstname != null);
    } 
    
    @AuraEnabled public User getUserCreate() {
        User p_u;
        Id p_userId;
        Savepoint sp = null;
        try {
            sp = Database.setSavepoint();
            if ( String.isNotEmpty ( userId ) ) {
                if ( !String.isNotEmpty ( contactId ) ) {
                    system.debug('getUserCreate 1 contactId = ' + contactId);
                    //ERROR USERNAME IS INTERNAL USER
                    Id createPersonAccountId  = createPersonAccount();
                    p_u = getUserRecord();
                    if (logintype == 'social') insert(p_u); /// TODO dedpens on social or reg
                    p_userId = Site.createExternalUser((SObject)p_u, accountId,null,true);
                } else {
                    p_userId = userId;
                    // TODO Update User
                }
            } 
            else if ( String.isNotEmpty ( contactId ) ) {
                Contact personaccount = [SELECT Id, UID__c FROM Contact WHERE Id = :contactId LIMIT 1];
                UID = personaccount.UID__c;
                p_u = getUserRecord();
                if (logintype == 'social') insert(p_u);
                p_userId = Site.createExternalUser((SObject)p_u, accountId);
            } 
            else {
                Id createPersonAccountId  = createPersonAccount();
                p_u = getUserRecord();
                if (logintype == 'social') insert(p_u); /// TODO dedpens on social or reg
                p_userId = Site.createExternalUser((SObject)p_u, accountId, null, true);
            }
            if (!Test.isRunningTest()) p_u = [SELECT Id, UserName, Email, LastName, FirstName, Alias, LanguageLocaleKey, Phone, City, Street, PostalCode, Country, State, LocaleSIDKey, EmailEncodingKey, TimeZoneSidKey, ProfileId FROM User WHERE Id = : p_userId];
            MP_Community_User_Create__e p_userCreateEvent = new MP_Community_User_Create__e(UserId__c = p_u.Id);
            EventBus.Publish(p_userCreateEvent);
            return p_u;

        } catch (Exception ex) {
            if (ex.getMessage().contains('You are already logged in') && p_u == null) {
                system.debug('Warning while registering community user WARN : ');
                if (!Test.isRunningTest()) p_u = [SELECT Id, UserName, Email, LastName, FirstName, Alias, LanguageLocaleKey, Phone, City, Street, PostalCode, Country, State, LocaleSIDKey, EmailEncodingKey, TimeZoneSidKey, ProfileId FROM User WHERE Id = : p_userId];
                return p_u;
            }
            else if (ex.getMessage().contains('You are already logged in') && p_u.Id != null) {
                system.debug('Warning username '  +username + ' ' +  p_u.Id + ' ' + p_u + ' ' + ex.getMessage());
                p_u = [SELECT Id, UserName, Email, LastName, FirstName, Alias, LanguageLocaleKey, Phone, City, Street, PostalCode, Country, State, LocaleSIDKey, EmailEncodingKey, TimeZoneSidKey, ProfileId FROM User WHERE username = : username LIMIT 1];
                system.debug('Warning while registering community user WARN : ');
                return p_u;
            } 
            else {
                system.debug('Error while registering community user ERROR : ' + ex.getMessage() + ex.getStackTraceString()+ ' ' + Site.getBaseUrl() + ex.getTypeName()  + ex.getCause());
                Database.rollback(sp);
                throw new applicationException('Error while registering community user ERROR : ' + ex.getMessage() + ex.getStackTraceString()+ ' ' + Site.getBaseUrl() + ex.getTypeName()  + ex.getCause() + getUserRecord());
            }
        }
    }

    public Id createPersonAccount() {
        List<Account> accrecords = [SELECT Id FROM Account WHERE PersonEmail = :email ];
        Account accrecord = new Account();
        if(!accrecords.isEmpty()) {
            accrecord  = accrecords[0];
        }
        accrecord.FirstName             = firstName;
        accrecord.LastName              = lastName;
        accrecord.PersonEmail           = email;
        accrecord.FirstName             = firstName;
        accrecord.LastName              = lastName;
        accrecord.PersonEmail           = email;
        accrecord.Phone                 = mobile;
        accrecord.PersonMobilePhone     = mobile;
        accrecord.ShippingStreet        = street;
        //accrecord.Shipping_Unit_Number__c = ''; //TODO
        accrecord.ShippingCity          = city;
        accrecord.ShippingState         = province;
        accrecord.ShippingPostalCode    = postal;
        accrecord.ShippingCountry       = country;
        accrecord.OwnerId               =  UserInfo.getUserId();  
        accrecord.RecordTypeId          = MP_SiteLoginUtilities.getRecordTypeId('Account', 'Individual'); 
        Database.upsert(accrecord);
        Account personaccount = [SELECT Id, PersonContactId, UID__pc FROM Account WHERE Id = :accrecord.Id LIMIT 1];
        accountId = accrecord.Id;
        UID = personaccount.UID__pc;
        contactId = personaccount.PersonContactId;
        return accrecord.Id;
    }


    public class applicationException extends Exception {}
}