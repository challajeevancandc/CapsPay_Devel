/**
 * This class is the view model for the PositivePayAutomation view of EOR section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.positivepayautomation.PositivePayAutomationModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-positivepayautomation-viewmodel',
	requires : ['CapsPay.model.eor.PositivePayAutomation'],
	stores : {
		positivePayAutomationList : {
			model : 'CapsPay.model.eor.PositivePayAutomation',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 5000,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			proxy : {
				type : 'ajax',
				url : 'positivePayAutomationController/getPositivePayAutomationDataList',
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
		        beforeload : 'onSortingPOSGridColumn'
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