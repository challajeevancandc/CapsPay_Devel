/**
 * inquiry - Employee model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.Employee', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idClient'
			},
			{
				name : 'idOffice'
			},
			{
				name : 'idProject'
			},
			{
				name : 'projectName'
			},
			{
				name : 'idBatch'
			},
			{
				name : 'isAdjustment',
			},
			{
				name : 'isCheckNumbersAssigned',
			},
			{
				name : 'workStartDate',
			},
			{
				name : 'workEndDate',
			},
			{
				name : 'locCode',
			},
			{
				name : 'locCode',
			},
			{
				name : 'occCode',
			},
			{
				name : 'amPayCode',
			},
			{
				name : 'payUnits',
			},
			{
				name : 'payAmount',
			},
			{
				name : 'hourlyScaleRate',
			},
			{
				name : 'payRate',
			},
			{
				name : 'unionId',
			},
			{
				name : 'amContractType',
			},
			{
				name : 'agentNum',
			},
			{
				name : 'invoiceNum',
			},
			{
				name : 'checkNumber',
			},
			{
				name : 'payDate',
			},
			{
				name : 'expMaskCorp',
			},
			{
				name : 'revMaskCorp',
			},
			{
				name : 'amCustomerNum',
			},
			{
				name : 'voucherNumber',
			},
			{
				name : 'pensionHours',
			},
			{
				name : 'paymentStatus',
			},
			{
				name : 'ssn',
			},
			{
				name : 'empName',
			},
			{
				name : 'idEorEmployee',
			},
			{
				name : 'payFrequency',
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