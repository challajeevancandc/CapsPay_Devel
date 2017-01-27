/**
 * Main->Eor-PositivePay model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.PositivePayAutomation', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'invoiceIds',
		type : 'string'
	}, {
		name : 'invoiceGroupId',
		type : 'int'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'employeeBankAccountNumber',
		type : 'string'
	}, {
		name : 'employeeBankRouteNumber',
		type : 'string'
	}, {
		name : 'paymentTypeIndication',
		type : 'string'
	}, {
		name : 'checkDate',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.checkDate), Helper.getDefaultDateFormat());
		}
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
	}]
});