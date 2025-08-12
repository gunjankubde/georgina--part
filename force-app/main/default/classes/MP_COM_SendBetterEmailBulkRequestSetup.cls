/**
 * @File Name			: MP_COM_SendBetterEmailBulkRequestSetup.cls
 * @Description			: CPE helper for creating a single bulk request - only returns the request
 * @Author		        : Jack D. Pond
 * @Group				: unofficialSF
 * @Last Modified By	: MuniPaaS Corporation
 * @Last Modified On	: 04-01-2024
 * @License				: LICENSE found in https://github.com/alexed1/LightningFlowComponents
 * @Modification Log	:
 *
 * Ver          Date        Author					Modification
 * 10-06-2020	10-06-2020	Jack Pond				Initial setup
 *
 **/

public without sharing class MP_COM_SendBetterEmailBulkRequestSetup {
  @invocableMethod(
    label='Send Better Email Bulk Request Setup'
    configurationEditor='c:mpcom_sendBetterEmailCPE'
  )
  public static List<List<MP_COM_SendBetterEmailRequest>> SendEmail(
    List<MP_COM_SendBetterEmailRequest> requests
  ) {
    List<List<MP_COM_SendBetterEmailRequest>> responseList = new List<List<MP_COM_SendBetterEmailRequest>>();
    responseList.add(requests);
    return responseList;
  }
}