/**
 * Admin's rules - Night Premium detail viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.rules.nightpremiumdetail.NightPremiumDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.NightPremiumDetail' ],
	alias : 'viewmodel.rules-nightpremiumdetail-viewmodel',
	stores : {
		/* NightPremium store declaration */
		nightPremiumDetailList : {
			model : 'CapsPay.model.rules.NightPremiumDetail',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});