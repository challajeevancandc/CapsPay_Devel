/**
 * Timecard - Expense model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.Expense', {
	extend : 'Ext.data.Model',
	// idProperty : 'timecardExpenseId',
	fields : [{
		name : 'timecardExpenseId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'timecardHeaderId',
		type : 'int'
	}, {
		name : 'expenseName',
		type : 'string'
	}, {
		name : 'expenseDate',
		type : 'string'
	}, {
		name : 'expenseDefinitionId',
		type : 'int'
	}, {
		name : 'expenseTaxable',
		type : 'float'
	}, {
		name : 'expenseQuantity',
		type : 'float'
	}, {
		name : 'expenseRate',
		type : 'float'
	}, {
		name : 'expenseLocation',
		type : 'string'
	}, {
		name : 'locationId',
		type : 'int'
	}, {
		name : 'projectLocationId',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'tk1Value',
		type : 'string'
	}, {
		name : 'tk2Value',
		type : 'string'
	}, {
		name : 'tk3Value',
		type : 'string'
	}, {
		name : 'tk4Value',
		type : 'string'
	}, {
		name : 'tk5Value',
		type : 'string'
	}, {
		name : 'tk6Value',
		type : 'string'
	}, {
		name : 'tk7Value',
		type : 'string'
	}, {
		name : 'tk8Value',
		type : 'string'
	}, {
		name : 'tk9Value',
		type : 'string'
	}, {
		name : 'tk10Value',
		type : 'string'
	}, {
		name : 'clientProdJobNumberId',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'string'
	}, {
		name : 'isHomeState',
		type : 'int'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'productionJobNumberDescription',
		type : 'string'
	}, {
		name : 'userId',
		type : 'string'
	}, {
			name : 'date1Value',
			type : 'int'
	}, {
			name : 'date2Value',
			type : 'int'
	}, {
			name : 'date3Value',
			type : 'int'
	}, {
			name : 'date4Value',
			type : 'int'
	}, {
			name : 'date5Value',
			type : 'int'
	}, {
			name : 'date6Value',
			type : 'int'
	}, {
			name : 'date7Value',
			type : 'int'
	}, {
			name : 'otherDate',
			type : 'string'
	},]
});