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

public without sharing class DTS_KnowledgeController {
    @AuraEnabled
    public static Knowledge__kav getArticle(String recordId, String lang) {
        System.debug('DTS_KnowledgeController : START : ' + recordId + ' ' + lang);
        if (lang == null || lang == '') lang = 'en_US';
        Knowledge__kav articles = new Knowledge__kav();
        if (recordId.startsWith('ka0')) {
            System.debug('DTS_KnowledgeController : query 1 : ' + recordId + ' ' + lang);
            articles = [SELECT 
                            Id,
                            KnowledgeArticleId, 
                            Title, 
                            Summary,
                            ArticleNumber,
                            LastPublishedDate,
                            DTS_Public_Body__c,
                            DTS_Header_Image__c,
                            UrlName
                        FROM 
                            Knowledge__kav
                        WHERE 
                            PublishStatus = 'Online' and Id = :recordId and Language = :lang ];
        } else {
            System.debug('DTS_KnowledgeController : query 3 : ' + recordId + ' ' + lang);
            articles = [SELECT 
                            Id,
                            KnowledgeArticleId, 
                            Title, 
                            Summary,
                            ArticleNumber,
                            LastPublishedDate,
                            DTS_Public_Body__c,
                            DTS_Header_Image__c,
                            UrlName
                        FROM 
                            Knowledge__kav
                        WHERE 
                            PublishStatus = 'Online' and Language = :lang and UrlName = :recordId];
            if (articles != null ) {
                System.debug('DTS_KnowledgeController : query 4 : ' + articles + ' ' + lang);
                articles = [SELECT 
                    Id,
                    KnowledgeArticleId, 
                    Title, 
                    Summary,
                    ArticleNumber,
                    LastPublishedDate,
                    DTS_Public_Body__c,
                    DTS_Header_Image__c,
                    UrlName
                FROM 
                    Knowledge__kav
                WHERE 
                    PublishStatus = 'Online' and Language = :lang and ArticleNumber = :articles.ArticleNumber];
            }

        }
        Integer i = 0;
        return articles;
    }
   

    @AuraEnabled(cacheable=true)
    public static List<Knowledge__kav> getArticlesByTopic(String topicId, String searchTerm, String lang) {
        System.debug('DTS_KnowledgeController.getArticlesByTopic : START : topicId:' + topicId);
        if (lang == null || lang == '') lang = 'en_US';
        if (searchTerm == null || searchTerm == '') searchTerm = '';
        
        List<Knowledge__kav> articles = new List<Knowledge__kav>();

        if (searchTerm == '') {
            articles = [SELECT
                            Id,
                            Title,
                            ArticleNumber,
                            UrlName,
                            Summary
                        FROM
                            Knowledge__kav
                        WHERE
                            PublishStatus = 'Online'
                            AND Language = :lang
                            AND IsVisibleInPkb = true
                            AND Id IN (
                                SELECT
                                    EntityId
                                FROM
                                    TopicAssignment
                                WHERE
                                    EntityKeyPrefix = 'ka0'
                                    AND TopicId = :topicId
                            )
                        ORDER BY
                            Title];
        } else {
            List<List<sObject>> searchList =  [FIND 
                            :searchTerm
                        RETURNING Knowledge__kav (
                            Id,
                            Title,
                            ArticleNumber,
                            UrlName,
                            Summary,
                            Language
                        WHERE Language = 'en_US' AND PublishStatus='Online' AND IsVisibleInPkb = true AND 
                            Id IN (
                                SELECT
                                    EntityId
                                FROM
                                    TopicAssignment
                                WHERE
                                    EntityKeyPrefix = 'ka0'
                                    AND TopicId = :topicId
                            )
                        ORDER BY Title)];
            articles = (List<Knowledge__kav>) searchList[0];
        }
        System.debug('DTS_KnowledgeController : getArticlesByTopic articles : ' + articles);
        return articles;
    }

    @AuraEnabled
    public static ArticleContentObject getCommunityArticle ( String recordId ) {
        system.debug('recordId = ' + recordId);
        ArticleContentObject aco = new ArticleContentObject();
        Knowledge__kav articles = [SELECT 
            Id,
            KnowledgeArticleId, 
            Title, 
            Summary,
            ArticleNumber,
            LastPublishedDate,
            DTS_Public_Body__c,
            DTS_Header_Image__c,
            DTS_Internal_Body__c,
            DTS_Customer_Script__c,
            UrlName
        FROM 
            Knowledge__kav
        WHERE 
            PublishStatus = 'Online' and ID = :recordId];

        aco.title = articles.Title;
        aco.articleNumber = articles.ArticleNumber;
        aco.summary =  articles.Summary;
        aco.body =  articles.DTS_Public_Body__c;
        aco.startField =  articles.LastPublishedDate;
        aco.image =  articles.DTS_Header_Image__c;
        aco.internal = articles.DTS_Internal_Body__c;
        aco.script = articles.DTS_Customer_Script__c;
        system.debug('aco = ' + aco);
        return aco;
    }

/*    @AuraEnabled
    public static String getBreadcrumbs(String urlName) {
        List<TopicAssignment> tas = [SELECT EntityId,NetworkId,TopicId from TopicAssignment WHERE Topic.ManagedTopicType LIKE '%Navigational%' AND EntityId IN (SELECT Id FROM KnowledgeArticleVersion WHERE UrlName = :urlName)];
        String json = MP_CommunityTopicCatalougeController.TopicCatalogCollection('bre');
        system.debug(json);
        return json;
    }
   */

    public class ArticleContentObject {
        @AuraEnabled public DateTime startField;
        @AuraEnabled public String articleNumber;
        @AuraEnabled public String title;
        @AuraEnabled public String body;
        @AuraEnabled public String script;
        @AuraEnabled public String internal;
        @AuraEnabled public String summary;
        @AuraEnabled public String image;
    }

}