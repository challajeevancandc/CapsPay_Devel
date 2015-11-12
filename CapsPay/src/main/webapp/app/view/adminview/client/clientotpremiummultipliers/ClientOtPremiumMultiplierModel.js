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
				url : 'clientOtPremiumMultiplierController/getClientOtPremiumMultiplierList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			},
			
			listeners : {
				datachanged : 'onStoreDataChanged'
			}
		},
		// for OT Based on Hours combo list
		otBasedOnHoursComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'OT-BASED-ON'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});