/**
 * This class is the view model for the DirectDepositAutomation view of EOR section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.directdepositautomation.DirectDepositAutomationModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-directdepositautomation-viewmodel',
	requires : ['CapsPay.model.eor.DirectDepositAutomation'],
	stores : {
		directDepositAutomationList : {
			model : 'CapsPay.model.eor.DirectDepositAutomation',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 5000,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			proxy : {
				type : 'ajax',
				url : 'directDepositAutomationController/getDirectDepositAutomationList',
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
			},
			listeners: {
		        beforeload : 'onSortingDDGridColumn'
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