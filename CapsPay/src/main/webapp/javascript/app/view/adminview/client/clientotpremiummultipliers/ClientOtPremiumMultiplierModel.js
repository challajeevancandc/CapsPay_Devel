/**
 * Client - Client OT Premium multiplier detail viewmodel.
 * 
 * @author kshahu 
 */

Ext.define('CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplierModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientotpremiummultiplier-viewmodel',
	requires : [ 'CapsPay.model.client.ClientOtPremiumMultiplier' ],
	stores : {
		clientOtPremiumMultiplierList : {
			model : 'CapsPay.model.client.ClientOtPremiumMultiplier',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientOTPremiumMultiplierController/getClientOTPremiumMultiplierList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		clientOtBasedOnHoursComboList : {
			model : 'CapsPay.model.client.ClientOtPremiumMultiplier',
			autoLoad : false,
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