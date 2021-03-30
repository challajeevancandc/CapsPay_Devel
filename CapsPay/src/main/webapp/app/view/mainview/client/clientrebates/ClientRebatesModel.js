/**
 * This class is the view model for the Client Rebates view of client section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientrebates.ClientRebatesModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientrebates-viewmodel',
	requires : ['CapsPay.model.client.ClientRebates'],
	stores : {
		clientRebatesList : {
			model : 'CapsPay.model.client.ClientRebates',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientRebatesController/getClientRebatesList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		rebateTypeList : {
			fields : ['rebateType'],
			data : [{
				"rebateType" : "WComp"
			}, {
				"rebateType" : "HF"
			}, {
				"rebateType" : "Tax"
			}]
		},
		revenueGlDebitAccountList : {
			model : 'CapsPay.model.eor.GLAccount',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'glAccountController/getGLAccountComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		revenueGlCreditAccountList : {
			model : 'CapsPay.model.eor.GLAccount',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'glAccountController/getGLAccountComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
	
	
});