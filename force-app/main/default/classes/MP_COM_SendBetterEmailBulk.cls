/**
 * @description       :
 * @author            : Mohith Shrivastava
 * @group             :
 * @last modified on  : 04-01-2024
 * @last modified by  : MuniPaaS Corporation
 * Modifications Log
 * Ver		Date		Author				Modification
 * 2.00.02	10-06-2020	Mohith Shrivastava	Initial Version - Action Flow for Send Better Email
 * 2.00.02	10-06-2020	Jack D. Pond		Simplified
 **/
public with sharing class MP_COM_SendBetterEmailBulk {
  @invocableMethod(label='Send Better Email Bulk')
  public static List<List<MP_COM_SendBetterEmailResponse>> MP_COM_SendBetterEmailBulk(
    List<List<MP_COM_SendBetterEmailRequest>> emailRequests
  ) {
    List<List<MP_COM_SendBetterEmailResponse>> emailResponses = new List<List<MP_COM_SendBetterEmailResponse>>();
    for (List<MP_COM_SendBetterEmailRequest> thisRequestList : emailRequests) {
      emailResponses.add(MP_COM_SendBetterEmail.SendEmail(thisRequestList));
    }
    return emailResponses;
  }
}