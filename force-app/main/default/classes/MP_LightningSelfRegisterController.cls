/**
 * @description       : 
 * @author            : Anesh Mistry (anesh@akmware.com)
 * @group             : 
 * @last modified on  : 01-05-2022
 * @last modified by  : Anesh Mistry (anesh@akmware.com)
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   01-05-2022   Anesh Mistry (anesh@akmware.com)   Initial Version
 * 2.0   23-01-2024   Navin Waghwani (nw@munipaas.com)   Added logic to pass mobile phone for Self Register from Portal
**/
global without sharing class MP_LightningSelfRegisterController {

    @InvocableMethod(label = 'Register User')
    public static List<FlowOutput> selfRegister(List<FlowInput> inputs) {
        List<FlowOutput> rets = new List<FlowOutput>();
        for(FlowInput input : inputs) {
            FlowOutput f = new FlowOutput(); 
            //Map<String,Object> inputVariablesMap = (Map<String,Object>)JSON.deserializeUntyped(input.inputVariablesJSON);
            String s = selfRegister (input.fname, input.lname, input.email, null,null,null,input.regConfirmUrl,null,input.startUrl, false, input.phone);
            if (s == null ) {
                f.error = false;
                f.message = '';
            } else {
                f.error = true;
                f.message = s;
            }
            rets.add(f);
        }
        return rets;
    }

    public class FlowInput {
        @InvocableVariable(label='JSON of Input Variables')
        public String inputVariablesJSON;

        @InvocableVariable(label='Email' description='Email to be registered')
        public String email;

        @InvocableVariable(label='First Name')
        public String fname;

        @InvocableVariable(label='Last Name')
        public String lname;

        @InvocableVariable(label='regConfirmUrl')
        public String regConfirmUrl;

        @InvocableVariable(label='startUrl')
        public String startUrl;
        
        // Added on 23/Jan/2024
        @InvocableVariable(label='Phone')
        public String phone;
    }
    public class FlowOutput {
        @InvocableVariable(label='Error')
        public Boolean error;
        @InvocableVariable(label='Message')
        public String message;
    }
    public MP_LightningSelfRegisterController() {}

    @TestVisible 
    private static boolean isValidPassword(String password, String confirmPassword) {
        return password == confirmPassword;
    }
    
    @TestVisible 
    private static boolean siteAsContainerEnabled(String communityUrl) {
        Auth.AuthConfiguration authConfig = new Auth.AuthConfiguration(communityUrl,'');
        return authConfig.isCommunityUsingSiteAsContainer();
    }
    
    @TestVisible 
    private static void validatePassword(User u, String password, String confirmPassword) {
        if(!Test.isRunningTest()) {
        Site.validatePassword(u, password, confirmPassword);
        }
        return;
    }
    
    @AuraEnabled
    public static String selfRegister(
                                        String firstname,
                                        String lastname,
                                        String email, 
                                        String password, 
                                        String confirmPassword, 
                                        String accountId, 
                                        String regConfirmUrl, 
                                        String extraFields, 
                                        String startUrl, 
                                        Boolean includePassword,
    									String phone) {

        MP_CommunityUser userRecord;
        //String networkId = Network.getNetworkId();
        System.debug('In LightningSelfRegisterController.selfRegister');
        System.debug('Running User: ' + UserInfo.getUserId());
        Savepoint sp = null;
        try {
            sp = Database.setSavepoint();
            User u = new User();
            if (lastname == null || String.isEmpty(lastname)) {
                return Label.Site.lastname_is_required;
            }
            
            if (email == null || String.isEmpty(email)) {
                return Label.Site.email_is_required;
            }
            
            userRecord = new MP_CommunityUser(email, firstname, lastname, phone);
            
            System.debug('userRecord: ' + userRecord);
            if (userRecord.userId != null) {
                Database.rollback(sp);
                return 'User already exists, try using the login page';
            } 
            else {
                u = userRecord.getUserCreate();
                if (u == null) {
                    return 'User Not created';
                } else {
                    return null;
                }
               // if(networkId != null && siteAsContainerEnabled(Network.getLoginUrl(networkId))) {
               //     u.put('UserPreferencesHideS1BrowserUI',true);
               // }
            }

            /*

            if (extraFields != null) {
                List<Object> extraFieldsList = (List<Object>) JSON.deserializeUntyped(extraFields);        
                for (Object thisFieldObject : extraFieldsList) {
                    Map<String,Object> thisField = (Map<String,Object>) thisFieldObject;
                    Schema.SObjectField sof = Schema.SObjectType.User.fields.getMap().get((String) thisField.get('fieldPath'));
                    u.put(sof, thisField.get('value'));
                }
            }
                        
            if (includePassword) {    
                if (!isValidPassword(password, confirmPassword)) {
                    return Label.site.passwords_dont_match;
                }
                validatePassword(u, password, confirmPassword);
            }
            else {
                password = null;
            }
            
            // lastName is a required field on user, but if it isn't specified, we'll default it to the username
            String userId = Site.createPortalUser(u, accountId, password);
            // create a fake userId for test.
            if (Test.isRunningTest()) {
                userId = 'fakeUserId';           
            }
            if (userId != null) { 
                if (password != null && password.length() > 1) {
                    ApexPages.PageReference lgn = Site.login(email, password, startUrl);
                    if(!Test.isRunningTest()) {
                     aura.redirect(lgn);
                    }
                }
                else {
                    ApexPages.PageReference confirmRef = new PageReference(regConfirmUrl);
                    if(!Test.isRunningTest()) {
                    aura.redirect(confirmRef);
                   }

                }
            }*/
            //return null;
        }
        catch (Exception ex) {
            Database.rollback(sp);
            return ex.getMessage();            
        }
    }
    
    @AuraEnabled
    public static List<Map<String,Object>> getExtraFields(String extraFieldsFieldSet) { 
        List<Map<String,Object>> extraFields = new List<Map<String,Object>>();
        Schema.FieldSet fieldSet = Schema.SObjectType.User.fieldSets.getMap().get(extraFieldsFieldSet);
        //if(!Test.isRunningTest()) {
        if (fieldSet != null) {
            for (Schema.FieldSetMember f : fieldSet.getFields()) {
                Map<String, Object> fieldDetail = new Map<String, Object>();
                fieldDetail.put('dbRequired', f.getDBRequired());
                fieldDetail.put('fieldPath', f.getFieldPath());
                fieldDetail.put('label', f.getLabel());
                fieldDetail.put('required', f.getRequired());
                fieldDetail.put('type', f.getType());
                fieldDetail.put('value', '');   // client will populate
                extraFields.add(fieldDetail);
            }}
    //}
        return extraFields;
    }
    
    @AuraEnabled
    global static String setExperienceId(String expId) {
        try {
            if (expId != null) {
                Site.setExperienceId(expId);   
            }
            return null; 
        } catch (Exception ex) {
            return ex.getMessage();            
        }        
    }  
}