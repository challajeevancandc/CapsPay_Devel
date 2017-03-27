/**
 * Client - Client Banking Information viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbankinginformation.ClientBankingInformationModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientbankinginformation-viewmodel',
	requires : ['CapsPay.model.client.ClientBankingInformation'],
	stores : {
		clientBankingInformationList : {
			model : 'CapsPay.model.client.ClientBankingInformation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientBankingInformationController/getClientBankingInformationList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		accountTypeList : {
			fields : ['accType', 'accTypeDesc'],
			data : [{
				"accType" : "C",
				"accTypeDesc" : "CHECKING"
			}, {
				"accType" : "S",
				"accTypeDesc" : "SAVINGS"
			}
			]
		}
	}

});