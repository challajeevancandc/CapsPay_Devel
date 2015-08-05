/**
 * Client - Client OT Premium multiplier detail viewmodel.
 * 
 * @author kshahu 
 */

Ext.define('CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplierDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientotpremiummultiplierdetail-viewmodel',
	requires : [ 'CapsPay.model.client.ClientOtPremiumMultiplier' ],
	stores : {
		clientOtPremiumMultiplierList : {
			model : 'CapsPay.model.client.ClientOtPremiumMultiplier',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientOtPremiumMultiplierController/getClientOtPremiumMultiplierList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		clientOtBasedOnHoursList : {
			model : 'CapsPay.model.client.ClientOtPremiumMultiplier',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientOtPremiumMultiplierController/getClientOtBasedOnHoursList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});