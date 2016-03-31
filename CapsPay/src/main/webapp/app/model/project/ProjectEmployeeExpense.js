Ext.define('CapsPay.model.project.ProjectEmployeeExpense', {
	extend : 'Ext.data.Model',
	idProperty : 'projectEmployeeExpenseId',
	fields : [
			{
				name : 'projectEmployeeExpenseId',
				type : 'int'
			},
			{
				name : 'expenseDefinitionId',
				type : 'int'
			},/*
			{
				name : 'expenseCode',
				type : 'string'
			},*/
			{
				name : 'expenseName',
				type : 'string'
			},
			{
				name : 'projectEmployeeId',
				type : 'int'
			},
			{
				name : 'tk1Value',
				type : 'string'
			},
			{
				name : 'tk2Value',
				type : 'string'
			},
			{
				name : 'tk3Value',
				type : 'string'
			},
			{
				name : 'tk4Value',
				type : 'string'
			},
			{
				name : 'tk5Value',
				type : 'string'
			},
			{
				name : 'tk6Value',
				type : 'string'
			},
			{
				name : 'tk7Value',
				type : 'string'
			},
			{
				name : 'tk8Value',
				type : 'string'
			},
			{
				name : 'tk9Value',
				type : 'string'
			},
			{
				name : 'tk10Value',
				type : 'string'
			},
			{
				name : 'expenseRate',
				type : 'float'
			},
			{
				name : 'expenseQuantity',
				type : 'float'
			},
			{
				name : 'expenseTaxable',
				type : 'float'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}
	]
});