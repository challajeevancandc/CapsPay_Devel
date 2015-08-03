/**
 * Main's Project - ProjectBatchFees model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectBatchFees', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idProject'
			},
			{
				name : 'idFeeType'
			},
			{
				name : 'idContract'
			},
			{
				name : 'idUnionLocal'
			},
			{
				name : 'isFlatFeeForBatch'
			},
			{
				name : 'isDefault'
			},
			{
				name : 'rate'
			},
			{
				name : 'amount'
			},
			{
				name : 'minInvoiceAmt'
			},
			{
				name : 'minPersonInvoiceAmt'
			},
			{
				name : 'capPersonInvoiceAmt'
			},
			{
				name : 'minPersonDayInvoiceAmt'
			},
			{
				name : 'capPersonDayInvoiceAmt'
			},
			{
				name : 'minPersonPeriodInvoiceAmt'
			},
			{
				name : 'capPersonPeriodInvoiceAmt'
			},
			{
				name : 'capTotalInvoiceAmt'
			},
			{
				name : 'createDatetime'
			},
			{
				name : 'aicpNumber'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]

});