/**
 * This class is the view model for the DirectDepositAutomation view of EOR section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.positivepayfileautomation.PositivePayFileAutomationModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-positivepayfileautomation-viewmodel',
	requires : ['CapsPay.model.eor.PositivePayFileAutomation'],
	stores : {
		positivePayFileAutomationList : {
			model : 'CapsPay.model.eor.PositivePayFileAutomation',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,// Helper.getDefaultPageSize(),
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