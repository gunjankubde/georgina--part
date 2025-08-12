/**
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 04-01-2024
 * @last modified by  : MuniPaaS Corporation 
 * Modifications Log
 * Ver   Date         Author                 Modification
 * 1.0   04-01-2024   MuniPaaS Corporation   Initial Version
**/
public inherited sharing class MP_COM_SendBetterEmailResponse {
  @invocableVariable
  @AuraEnabled
  public Boolean isSuccess;

  @invocableVariable
  @AuraEnabled
  public String templateUsed;

  @invocableVariable
  @AuraEnabled
  public List<String> taskIds;

  @invocableVariable
  @AuraEnabled
  public String errors;

  @invocableVariable
  @AuraEnabled
  public List<String> taskErrors;

  public Integer index; // variable that assigns internal Id

  public MP_COM_SendBetterEmailResponse() {
    taskIds = new List<String>();
    taskErrors = new List<String>();
  }
}