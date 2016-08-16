/**
 * Timecard Expense viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.timecard.expense.ExpenseModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.timecard-expense-viewmodel',
	requires : ['CapsPay.model.timecard.Expense', 'CapsPay.model.system.Location', 'CapsPay.model.client.ClientProdJobNumber'],
	stores : {
		timecardExpenseList : {
			model : 'CapsPay.model.timecard.Expense',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'expenseController/getTimecardExpenseList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		expenseComboList : {
			fields : [{
				name : 'expenseDefinitionId',
				type : 'int'
			}, {
				name : 'expenseName',
				type : 'string'
			}, {
				name : 'expenseCode',
				type : 'string'
			}, {
				name : 'isShowLocation',
				type : 'int'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'expenseDefinitionController/getExpenseDefinitionComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		loactionComboList : {
			fields : ['projectLocationId', 'locationId', 'locationCode'],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getProjectWorkLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		clientProdJobNumberComboList : {
			model : 'CapsPay.model.client.ClientProdJobNumber',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientProdJobNumberController/getClientProdJobNumberComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});