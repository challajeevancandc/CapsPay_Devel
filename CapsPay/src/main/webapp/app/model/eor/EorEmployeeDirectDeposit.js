/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeDirectDeposit', {
	extend : 'Ext.data.Model',
	//idProperty : 'eorEmployeePaymentId',
	fields : [{
		name : 'eorEmployeePaymentId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'bankName',
		type : 'string'
	}, {
		name : 'bankRoute',
		type : 'string'
	}, {
		name : 'accountType',
		type : 'string'
	}, {
		name : 'bankAccount',
		type : 'string'
	}, {
		name : 'limitAmount',
		type : 'float'
	},{
		name : 'percentAmount',
		type : 'int'
	},{
		name : 'splitBy',
		type : 'string'
	},{
		name : 'preNoteStatus',
		type : 'string'
	}, {
		name : 'preNoteStatusDate',
		type : 'string'
	}, {
		name : 'sequence',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'createDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'isPaperlessCheckStub',
		type : 'int'
	}, {
		name : 'isDirectDeposit',
		type : 'int'
	},{
		name : 'accountOwner',
		type : 'string'
	}]
});