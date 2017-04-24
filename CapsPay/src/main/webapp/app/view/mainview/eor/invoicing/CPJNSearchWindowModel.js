/**
 * Main's eor - CPJN viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.eor.invoicing.CPJNSearchWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.client.ClientProdJobNumber'],
	alias : 'viewmodel.eor-invoicing-cpjnsearch-viewmodel',
	stores : {
		/* vendor store declaration */
		cpjnSearchList : {
			model : 'CapsPay.model.client.ClientProdJobNumber',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientProdJobNumberController/getClientProdJobNumberSearchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		// for CPJN Combo
		cpjnComboList : {
			fields : ['id', 'value'],
			data : [{
				"id" : "productionJobNumber",
				"value" : "CPJN"
			}, {
				"id" : "productionJobNumberDescription",
				"value" : "Decription"
			}]
		}
	/* declaration end */
	}
});