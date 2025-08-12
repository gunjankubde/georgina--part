SUBSTITUTE(
   SUBSTITUTE(
      LEFT($Api.Partner_Server_URL_640 ,
         FIND("/services", $Api.Partner_Server_URL_640)-1),
      ".my.salesforce.com", ".my.site.com"),
   ".lightning.force.com", ".my.site.com")
& "/s/detail/" & Id


System.debug('Result ' + MP_BamboraService.checkPaymentEligibility('0kxAq000000QXwPIAW'));