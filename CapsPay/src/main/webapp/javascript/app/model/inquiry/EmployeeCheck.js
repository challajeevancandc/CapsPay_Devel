/**
 * inquiry - EmployeeCheck model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.EmployeeCheck', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idClient'
			},
			{
				name : 'idProject'
			},
			{
				name : 'idBatch'
			},
			{
				name : 'checkNum',
			},
			{
				name : 'bankNum',
			},
			{
				name : 'checkDate',
			},
			{
				name : 'startDate',
			},
			{
				name : 'endDate',
			},
			{
				name : 'checkAmount',
			},
			{
				name : 'eftAmount',
			},
			{
				name : 'paid',
			},
			{
				name : 'paidDate',
			},
			{
				name : 'voided',
			},
			{
				name : 'voidDate',
			},
			{
				name : 'taxState',
			},
			{
				name : 'taxableAmount',
			},
			{
				name : 'nontaxAmount',
			},
			{
				name : 'checkType',
			},
			{
				name : 'invoiceNum',
			},
			{
				name : 'paymentType',
			},
			{
				name : 'clearedDate',
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}]

});