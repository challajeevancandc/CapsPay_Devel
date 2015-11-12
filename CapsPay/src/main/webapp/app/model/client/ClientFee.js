/**
 * Admin's Client - ClientFee model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientFee', {
	extend : 'Ext.data.Model',
	idProperty : 'clientFeeId',
	fields : [
			{
				name : 'clientFeeId',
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
				name : 'minimumPersonInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capPersonInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minimumPersonDayInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minimumPersonDayInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minimumPersonPeriodInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capPersonPeriodInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minimumInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capTotalInvoiceAmount',
				type : 'float'
			},
			{
				name : 'notBeforePayDate',
				type : 'string',
				convert : function(v, record) {
					return (record.data.notBeforePayDate == '1900-01-01')?'':((record.data.notBeforePayDate == null) ? '' :record.data.notBeforePayDate);
				}
				/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.notBeforePayDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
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