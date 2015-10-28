/**
 * Admin's rules - Night Premium detail viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.nightpremiumdetail.NightPremiumDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.NightPremiumDetail' ],
	alias : 'viewmodel.rules-nightpremiumdetail-viewmodel',
	stores : {
		/* NightPremiumDetail store declaration */
		nightPremiumDetailList : {
			model : 'CapsPay.model.rules.NightPremiumDetail',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'nightPremiumDetailController/getNightPremiumDetailList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Night Premium combo list
		nightPremiumComboList : {
			model : 'CapsPay.model.rules.NightPremium',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'nightPremiumController/getNightPremiumComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});