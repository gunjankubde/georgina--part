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
 * @author            : MuniPaaS Corporation (AKM)
 * @group             : 
 * @last modified on  : 12-21-2024
 * @last modified by  : MuniPaaS Corporation
**/

@IsTest 
public with sharing class DTS_KnowledgeControllerTest {
    @IsTest
    public static void testMethods() {
        Account myAccount = new Account();
        myAccount.Name = 'Test';
        myAccount.Phone = '8273929282';
        myAccount.RecordTypeId = DTS_Utilities.getRecordTypeId('Account', 'Business');
        insert myAccount;

        Contact myContact = new Contact();
        myContact.FirstName = 'Test';
        myContact.LastName = 'Test';
        myContact.AccountId = myAccount.Id;
        myContact.Phone = '8273929282';
        //myContact.RecordTypeId = DTS_Utilities.getRecordTypeId('Contact', 'Business_Contact');
        insert myContact;  

        Case myCase = new Case();
        myCase.AccountId = myAccount.Id;
        myCase.ContactId = myContact.Id;
        //myCase.RecordTypeId = DTS_Utilities.getRecordTypeId('Case', 'General_Inquiry');
        myCase.Origin = 'Phone';
        insert myCase;  

        Profile p = [SELECT id, Name FROM Profile where name = 'System Administrator' ].get(0);  
        User u = new User(firstname= 'Samuel',
                  lastname='XXXX',
                  Alias='Samuel',
                  email = 'anesh@munipaas.com',
                  username= 'anesh@munipaas.com.testing', 
                  profileId= p.id, 
                  emailencodingkey='UTF-8',
                  languagelocalekey='en_US',
                  localesidkey='en_US',
                  UserPermissionsKnowledgeUser = true,
                  timezonesidkey='America/Los_Angeles');
        insert u;	 

        system.runAs(u) {
            Knowledge__kav myKA = new Knowledge__kav();
            myKA.Title = 'AAA';
            myKA.URLName = 'aaa';
            myKA.RecordTypeId = DTS_Utilities.getRecordTypeId('Knowledge__kav', 'Service_Article');
            insert myKA;  
            knowledge__kav obj1 = [SELECT Id,Title,KnowledgeArticleId, ArticleNumber FROM knowledge__kav WHERE id =: myKA.Id];
            KbManagement.PublishingService.publishArticle(obj1.KnowledgeArticleId, true);

            Case c = [SELECT Id FROM Case LIMIT 1];
            Knowledge__kav ka = [SELECT Id, Language FROM Knowledge__kav WHERE PublishStatus = 'Online' LIMIT 1];
       
            DTS_KnowledgeController.getArticle(ka.Id, ka.Language);
            DTS_KnowledgeController.getArticlesByTopic(ka.Id,'AAA',ka.Language);
            DTS_KnowledgeController.getArticlesByTopic(ka.Id,'',ka.Language);
            DTS_KnowledgeController.getCommunityArticle(ka.Id);
        }
    }
}