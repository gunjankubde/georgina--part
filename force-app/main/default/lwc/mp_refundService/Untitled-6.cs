// 1) Same-day void (full amount)
Mp_BamboraRefundService.reversePayment('12345678',  45.50, true);

// 2) Partial refund after settlement
Mp_BamboraRefundService.reversePayment('a0NAq000008pm2nMAA');




SYstem.debug(Mp_BamboraRefundService.toDatetime('2025-06-26T04:49:52'));