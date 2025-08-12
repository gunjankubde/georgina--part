/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 07-19-2023
 * @last modified by  : Anesh Mistry
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   07-18-2023   Anesh Mistry   Initial Version
 * 2.0   01-23-2024   Navin Waghwani Worked to improve code coverage
**/
@IsTest public with sharing class MP_CommunityUserTest {
    @IsTest(SeeAllData=true) 
    public static void test1() {
        MP_CommunityUser controller = new MP_CommunityUser();
        controller.firstName = 'FirstName';
        controller.lastName = 'LastName';
        controller.email = 'test@force.com';
        controller.communityNickname = 'testnick';
        controller.alias   = 'testalias';
        String ss = controller.communityNickname;
        String s = controller.alias;
        User u = controller.getUserRecord();
        Boolean b = controller.getCheckCanCreate();
        User u2 = controller.getUserCreate();
        MP_CommunityUser controller2 = new MP_CommunityUser('test@force2.com');
        MP_CommunityUser controller3 = new MP_CommunityUser('test@force3.com','FirstName3','LastName3');
        MP_CommunityUser controller4 = new MP_CommunityUser('test@force3.com','FirstName3','LastName3', '1234657890');
        MP_CommunityUser controller5 = new MP_CommunityUser('test@force.com','FirstName3','LastName3');
    }
    
}