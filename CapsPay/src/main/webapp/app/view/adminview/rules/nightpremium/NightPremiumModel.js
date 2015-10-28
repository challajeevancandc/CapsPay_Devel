/**
 * Admin's rules - Night Premium  viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.nightpremium.NightPremiumModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.NightPremium' ],
	alias : 'viewmodel.rules-nightpremium-viewmodel',
	stores : {
		/* NightPremium store declaration */
		nightPremiumList : {
			model : 'CapsPay.model.rules.NightPremium',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'nightPremiumController/getNightPremiumList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});