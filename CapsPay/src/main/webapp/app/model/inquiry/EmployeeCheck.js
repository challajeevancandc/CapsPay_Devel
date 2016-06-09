/**
 * inquiry - EmployeeCheck model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.EmployeeCheck', {
	extend : 'Ext.data.Model',
	fields : [
	      	{
				name : 'batchId',
				type : 'string'		
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'amCustomerNum',
				type : 'string'
			},
			{
				name : 'checkNumber',
				type : 'string'
			},
			{
				name : 'bankNumber',
				type : 'string'		
			},
			{
				name : 'checkDate',
				type : 'string'
			},
			{
				name : 'startDate',
				type : 'string'
			},
			{
				name : 'endDate',
				type : 'string'
			},
			{
				name : 'checkAmount',
				type : 'float'
			},
			{
				name : 'eftAmount',
				type : 'float'
			},
			{
				name : 'paid',
				type : 'float'
			},
			{
				name : 'paidDate',
				type : 'string'
			},
			{
				name : 'voided',
				type : 'string'
			},
			{
				name : 'voidDate',
				type : 'string'
			},
			{
				name : 'taxState',
				type : 'string'
			},
			{
				name : 'taxableAmount',
				type : 'float'
			},
			{
				name : 'nontaxAmount',
				type : 'float'
			},
			{
				name : 'checkType',
				type : 'string'
			},
			{
				name : 'payeeSSN',
				type : 'string'
			},
			{
				name : 'invoiceNumber',
				type : 'string'
			},
			{
				name : 'paymentType',
				type : 'string'
			},
			{
				name : 'clearedDate',
				type : 'string'
			},{
				name : 'payeeSSN',
				type : 'string'
			},{
				name : 'payeeName',
				type : 'string'
			},{
				name : 'payeeCorp',
				type : 'string'
			}/*,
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}*/]

});