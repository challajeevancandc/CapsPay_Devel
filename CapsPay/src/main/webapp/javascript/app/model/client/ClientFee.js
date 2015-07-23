/**
 * Admin's Client - ClientFee model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientFee', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'feeType'
			},
			{
				name : 'description'
			},
			{
				name : 'costCode'
			},
			{
				name : 'rate'
			},
			{
				name : 'isDefault'
			},
			{
				name : 'createDatetime'
			},
			{
				name : 'idClientFee'
			},
			{
				name : 'idFeeType'
			},
			{
				name : 'defaultRate'
			},
			{
				name : 'notBeforeClientPayrollWeeks'
			},
			{
				name : 'notBeforeClientTotalGross'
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
				name : 'minInvoiceAmt'
			},
			{
				name : 'capTotalInvoiceAmt'
			},
			{
				name : 'notBeforePayDate'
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