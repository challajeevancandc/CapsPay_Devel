/**
 * Main->Eor-PositivePayFile model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.PositivePayFileAutomation', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'invoiceId',
		type : 'int'
	}, {
		name : 'invoiceGroupId',
		type : 'int'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'bankAccountNumber',
		type : 'string'
	},{
		name : 'eorName',
		type : 'string'
	},{
		name : 'bankRouteNumber',
		type : 'string'
	},{
		name : 'paymentType',
		type : 'string'
	},{
		name : 'checkDate',
		type : 'string'
	}, {
		name : 'employerBankRouteNumber',
		type : 'string'
	}, {
		name : 'employeeName',
		type : 'string'
	}, {
		name : 'amCustomerNumber',
		type : 'string'
	}, {
		name : 'checkNumber',
		type : 'string'
	}, {
		name : 'checkAmount',
		type : 'string'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}]
});