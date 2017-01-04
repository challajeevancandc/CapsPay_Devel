/**
 * This class is the view model for the DirectDeposit view of EOR section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.directdeposit.DirectDepositModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-directdeposit-viewmodel',
	requires : ['CapsPay.model.eor.DirectDeposit'],
	stores : {
		directDepositList : {
			model : 'CapsPay.model.eor.DirectDeposit',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			proxy : {
				type : 'ajax',
				url : 'directDepositController/getDirectDepositList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortOrder',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : 'data',
					totalProperty : 'total'
				}
			}
		},
		
		bankAccountList : {
			model : 'CapsPay.model.eor.BankAccount',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'bankAccountController/getBankAccountComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});