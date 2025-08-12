({
  waitFor : function(selector, tries, delay) {
    return new Promise((resolve, reject) => {
      (function poll(n){
        const el = document.querySelector(selector);
        if (el) return resolve(el);
        if (n <= 0) return reject(new Error('Not found: ' + selector));
        setTimeout(() => poll(n - 1), delay);
      })(tries);
    });
  },

  mountFields : function() {
    if (window._b_mounting || window._b_mounted) return;   // <-- guard
    window._b_mounting = true;

    if (typeof window.customcheckout !== 'function') {
      console.error('Bambora SDK not found'); 
      window._b_mounting = false;
      return;
    }

    const cc = window.customcheckout();
    window._b_cc = cc; // expose instance for LWC

    const baseOpts   = { placeholder:'', style:{ base:{ fontSize:'16px', color:'#000' }, error:{ color:'red' } },
                         classes:{ base:'bambora-input', error:'bambora-input-error' } };
    const numberOpts = Object.assign({}, baseOpts, { brands:['visa','mastercard'] }); // brand ONLY on card-number

    Promise.all([
      this.waitFor('#card-number', 40, 50),
      this.waitFor('#card-expiry', 40, 50),
      this.waitFor('#card-cvv',    40, 50)
    ])
    .then(() => {
      cc.create('card-number', numberOpts).mount('#card-number');
      cc.create('expiry',      baseOpts).mount('#card-expiry');
      cc.create('cvv',         baseOpts).mount('#card-cvv');
      console.log('Bambora fields mounted');
      window._b_mounted = true;
    })
    .catch(err => console.error('Wrapper not found', err))
    .finally(() => { window._b_mounting = false; });
  }
})