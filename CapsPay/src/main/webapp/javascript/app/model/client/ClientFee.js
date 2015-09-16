/**
 * Admin's Client - ClientFee model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientFee', {
	extend : 'Ext.data.Model',
	idProperty : 'clientFeeTypeId',
	fields : [
			{
				name : 'clientFeeTypeId',
				type : 'int'
			},
			{
				name : 'feeType',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'costCode',
				type : 'string'
			},
			{
				name : 'rate',
				type : 'float'
			},
			{
				name : 'isDefault',
				type : 'int'
			},
			{
				name : 'createDatetime',
				type : 'date'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'feeTypeId',
				type : 'int'
			},
			{
				name : 'defaultRate',
				type : 'float'
			},
			{
				name : 'notBeforeClientPayrollWeeks',
				type : 'int'
			},
			{
				name : 'notBeforeClientTotalGross',
				type : 'float'
			},
			{
				name : 'minPersonInvoiceAmt',
				type : 'float'
			},
			{
				name : 'capPersonInvoiceAmt',
				type : 'float'
			},
			{
				name : 'minPersonDayInvoiceAmt',
				type : 'float'
			},
			{
				name : 'capPersonDayInvoiceAmt',
				type : 'float'
			},
			{
				name : 'minPersonPeriodInvoiceAmt',
				type : 'float'
			},
			{
				name : 'capPersonPeriodInvoiceAmt',
				type : 'float'
			},
			{
				name : 'minInvoiceAmt',
				type : 'float'
			},
			{
				name : 'capTotalInvoiceAmt',
				type : 'float'
			},
			{
				name : 'notBeforePayDate',
				type : 'date'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});