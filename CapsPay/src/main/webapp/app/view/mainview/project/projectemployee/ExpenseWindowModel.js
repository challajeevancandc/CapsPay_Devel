/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.project.projectemployee.ExpenseWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.project.ProjectEmployeeExpense'],
	alias : 'viewmodel.project-projectemployee-expensewindow-viewmodel',
	stores : {
		/* Employee store declaration */
		expenseWindowList : {
			model : 'CapsPay.model.project.ProjectEmployeeExpense',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'projectEmployeeController/getProjectEmployeeExpenseList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		expenseDefinitionComboList : {
			model : 'CapsPay.model.system.ExpenseDefinition',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'expenseDefinitionController/getExpenseDefinitionComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		expenseOccupationComboList : {
			fields : ['occupationId', 'occupationCode', 'description'],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'projectEmployeeController/getExpenseOccupationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});